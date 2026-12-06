package vcode

import lex "../libs/lexer"
import "core:fmt"
import "core:strings"

lut_data :: struct {
	name: string,
	type: qbe_types,
}

LUT: [dynamic]lut_data

qop :: enum {
	none,
	assign,
	add,
	sub,
	mul,
	div,
	mod,
	eq,
	ne,
	lt,
	le,
	gt,
	ge,
	and_,
	or_,
	xor,
	shl,
	shr,
	neg,
	not_, // unary
	call,
}

qtype :: enum (u16) {
	none,
	function,
	quad_blocks,
	quad_blocke,
	expr,
}


qfn :: struct {
	name: string,
	type: qbe_types,
}

qtemp :: struct {
	opnd: string,
	ty:   qbe_types,
}


qexpr :: struct {
	op:  qop,
	ty:  qbe_types,
	dst: string,
	a:   string,
	b:   string,
}

quad :: struct {
	type: qtype,
	data: union {
		qfn,
		qexpr,
	},
}


quads: [dynamic]quad

// One-token pushback. Statement parsers consume the first token after the
// statement (e.g. the closing '}') as they stop. Pushing it back lets the
// driver loop dispatch it instead of `for lex.get_token` skipping it.
_pushback: lex.token
_has_pushback: bool

next_token :: proc(l: ^lex.lexer) -> bool {
	if _has_pushback {
		l.token = _pushback
		_has_pushback = false
		return true
	}
	return lex.get_token(l)
}

unget_token :: proc(l: ^lex.lexer) {
	if l.token.type == .either_end_or_failure do return
	_pushback = l.token
	_has_pushback = true
}

temp_count: int

new_temp :: proc(ty: qbe_types) -> string {
	defer temp_count += 1
	return fmt.aprintf("%%t%d", temp_count)
}

prec :: proc(t: lex.token_id) -> int {
	#partial switch t {
	case .oror:
		return 1
	case .andand:
		return 2
	case .or:
		return 3
	case .xor:
		return 4
	case .and:
		return 5
	case .eq, .notq:
		return 6
	case .less, .lesseq, .greater, .greatereq:
		return 7
	case .shl, .shr:
		return 8
	case .plus, .minus:
		return 9
	case .mult, .div, .mod:
		return 10
	case .power:
		return 11
	}
	return 0
}

parse_expr :: proc(l: ^lex.lexer, min_prec: int) -> (lhs: qtemp, ok: bool) {
	lhs = parse_primary(l) or_return

	for {
		p := prec(l.token.type)
		if p == 0 || p <= min_prec do break

		op := l.token.type
		if !lex.get_token(l) do return {}, false

		// left-assoc: recurse with `p`; right-assoc (power): recurse with `p - 1`
		rhs := parse_expr(l, p) or_return
		lhs = emit_binop(op, lhs, rhs) or_return
	}
	return lhs, true
}

parse_primary :: proc(l: ^lex.lexer) -> (out: qtemp, ok: bool) {
	#partial switch l.token.type {
	case .intlit:
		v := qtemp {
			opnd = fmt.aprintf("%d", l.token.intlit),
			ty   = .I32,
		}
		// EOF here just ends the expression, it is not an error.
		lex.get_token(l)
		return v, true

	case .floatlit:
		v := qtemp {
			opnd = fmt.aprintf("d_%v", l.token.floatlit),
			ty   = .F64,
		}
		lex.get_token(l)
		return v, true

	case .minus, .not, .tilde:
		op := l.token.type
		if !lex.get_token(l) do return {}, false
		v := parse_primary(l) or_return
		return emit_unop(op, v)

	case .id:
		name := l.token.str
		lex.get_token(l)
		// call?
		if l.token.type == .punct && l.token.intlit == '(' {
			return parse_call(l, name) // consumes '(' ... ')'
		}
		ty := lookup_var(name) // LUT scan
		return qtemp{opnd = fmt.aprintf("%%%s", name), ty = ty}, true

	case .punct:
		if l.token.intlit == '(' {
			if !lex.get_token(l) do return {}, false
			v := parse_expr(l, 0) or_return
			if !(l.token.type == .punct && l.token.intlit == ')') do return {}, false
			lex.get_token(l) // EOF after ')' is fine
			return v, true
		}
	}
	fmt.eprintfln(
		"%s:%d:%d expected expression, got {}",
		l.token.file,
		l.token.row,
		l.token.col,
		l.token.type,
	)
	return {}, false
}

// Map a lexer token to the corresponding quad opcode.
qop_of :: proc(t: lex.token_id) -> qop {
	#partial switch t {
	case .assign:
		return .assign
	case .plus:
		return .add
	case .minus:
		return .sub
	case .mult:
		return .mul
	case .div:
		return .div
	case .mod:
		return .mod
	case .eq:
		return .eq
	case .notq:
		return .ne
	case .less:
		return .lt
	case .lesseq:
		return .le
	case .greater:
		return .gt
	case .greatereq:
		return .ge
	case .and, .andand:
		return .and_
	case .or, .oror:
		return .or_
	case .xor:
		return .xor
	case .shl:
		return .shl
	case .shr:
		return .shr
	}
	return .none
}

// Look up a variable's type in the symbol table.
lookup_var :: proc(name: string) -> qbe_types {
	for e in LUT {
		if e.name == name do return e.type
	}
	fmt.eprintfln("unknown variable (%s)", name)
	return .none
}

// Parse and emit a unary expression.
emit_unop :: proc(t: lex.token_id, v: qtemp) -> (qtemp, bool) {
	op: qop
	#partial switch t {
	case .minus:
		op = .neg
	case .not, .tilde:
		op = .not_
	case:
		fmt.eprintfln("unknown unary operator ({})", t)
		return {}, false
	}
	dst := new_temp(v.ty)
	append(
		&quads,
		quad{type = .expr, data = qexpr{op = op, ty = v.ty, dst = dst, a = v.opnd}},
	)
	return qtemp{opnd = dst, ty = v.ty}, true
}

// Parse a function call. The current token is the opening '('.
parse_call :: proc(l: ^lex.lexer, name: string) -> (qtemp, bool) {
	if !lex.get_token(l) do return {}, false // consume '('

	args: [dynamic]string
	defer delete(args)

	for !(l.token.type == .punct && l.token.intlit == ')') {
		arg, ok := parse_expr(l, 0)
		if !ok do return {}, false
		append(&args, arg.opnd)
		if l.token.type == .punct && l.token.intlit == ',' {
			if !lex.get_token(l) do return {}, false
		}
	}
	if !lex.get_token(l) do return {}, false // consume ')'

	dst := new_temp(.I32)
	append(
		&quads,
		quad {
			type = .expr,
			data = qexpr {
				op = .call,
				ty = .I32,
				dst = dst,
				a = fmt.aprintf("%%%s", name),
				b = strings.join(args[:], ", "),
			},
		},
	)
	return qtemp{opnd = dst, ty = .I32}, true
}

emit_binop :: proc(t: lex.token_id, a, b: qtemp) -> (qtemp, bool) {
	if a.ty != b.ty {
		fmt.eprintln("type mismatch in binary op (promotion not implemented)")
		return {}, false
	}
	ty := a.ty
	if t == .eq ||
	   t == .notq ||
	   t == .less ||
	   t == .lesseq ||
	   t == .greater ||
	   t == .greatereq ||
	   t == .andand ||
	   t == .oror {
		ty = .I32 // QBE comparison results are word-sized
	}
	dst := new_temp(ty)
	append(
		&quads,
		quad {
			type = .expr,
			data = qexpr{op = qop_of(t), ty = ty, dst = dst, a = a.opnd, b = b.opnd},
		},
	)
	return qtemp{opnd = dst, ty = ty}, true
}

make_quads :: proc(l: ^lex.lexer) -> bool {
	#partial switch l.token.type {
	case .custom:
		#partial switch cast(L_Custom)l.token.custom_data {
		case .aff:
			dest := l.token.str
			if !lex.get_token(l) do return false // '='
			if !lex.get_token(l) do return false // first token of rhs
			rhs, ok := parse_expr(l, 0)
			if !ok do return false
			append(
				&quads,
				quad {
					type = .expr,
					data = qexpr {
						op = .assign,
						ty = rhs.ty,
						dst = fmt.aprintf("%%%s", dest),
						a = rhs.opnd,
					},
				},
			)
			// parse_expr stopped on the token after the expression (e.g. '}'
			// or ';'); hand it back to the driver loop so it gets dispatched.
			unget_token(l)
		case .fn:
			deconstruct := strings.split(l.token.str, " ")
			assert(
				len(deconstruct) == 2,
				"when the fn was found it did not find the name and type for some reason",
			)
			type := deconstruct[0]
			name := deconstruct[1]

			append(
				&quads,
				{type = .function, data = (qfn){name = name, type = base_type_to_qbe(type)}},
			)

			if !lex.get_token(l) do return false
			if !lex.get_token(l) do return false
			if !lex.get_token(l) do return false
			if !lex.get_token(l) do return false // '('
			if !lex.get_token(l) do return false // first arg or ')'

			for !(l.token.type == .punct && l.token.intlit == ')') {
				assert(false, "arg parsing has not been implemented")
				if l.token.type != .id {
					fmt.eprintln("expected id after (")
					return false
				}

				// name := l.token.str
				// if !lex.get_token(l) do return false
				// assert(l.token.intlit == ':', "expected : after arg name")
				// if !lex.get_token(l) do return false
				// t := parse_type(l, out)
				// if t == .none do return false

				// fmt.sbprintf(out, " %s %%%s, ", qbe_types_str[t], name)

				if !lex.get_token(l) do return false
				if l.token.intlit == ',' do if !lex.get_token(l) do return false
			}

			if !lex.get_token(l) do return false
			if !lex.get_token(l) do return false
		// if !lex.get_token(l) do return false

		case .var:
			name := l.token.str
			if !lex.get_token(l) do return false
			if !lex.get_token(l) do return false

			append(&LUT, {name = name, type = base_type_to_qbe(l.token.str)})
		}
	case .punct:
		if l.token.intlit == '{' {
			append(&quads, {type = .quad_blocks})
		}
		if l.token.intlit == '}' {
			append(&quads, {type = .quad_blocke})
		}
		// ';' is a statement terminator, nothing to emit.
		if l.token.intlit == ';' {}

	case:
		fmt.eprintfln(
			"unknown token type %s:%d:%d ({})",
			l.token.file,
			l.token.row,
			l.token.col,
			l.token.type,
		)

	}


	return true
}
