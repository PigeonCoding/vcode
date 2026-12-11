package vcode

import lex "../libs/lexer"
import "core:fmt"
import "core:strings"


L_Custom :: enum {
	none,
	fn,
	var,
	aff,
	fn_call,
}

// nth token ahead (1 = next) is the punctuation `ch`.
peek_punct :: proc(l: ^lex.lexer, n: int, ch: byte) -> bool {
	t, ok := lex.peek_token(l, n)
	return ok && t.type == .punct && t.intlit == i64(ch)
}

// nth token ahead (1 = next) is the identifier `s`.
peek_id :: proc(l: ^lex.lexer, n: int, s: string) -> bool {
	t, ok := lex.peek_token(l, n)
	return ok && t.type == .id && t.str == s
}

lexer_custom :: proc(l: ^lex.lexer, c: lex.lexer) -> lex.lexer {
	m := c

	// `name :: fn(args): type` -- hand the parser "<type> <name>".
	if m.token.type == .id &&
	   peek_punct(l, 1, ':') &&
	   peek_punct(l, 2, ':') &&
	   peek_id(l, 3, "fn") {
		name := m.token.str
		i := 4
		depth := 0

		// Walk to the matching `)` of the parameter list.
		for {
			t, ok := lex.peek_token(l, i)
			if !ok do return m
			if t.type == .punct {
				if t.intlit == '(' {
					depth += 1
				} else if t.intlit == ')' {
					depth -= 1
					if depth <= 0 do break
				}
			}
			i += 1
		}
		if !peek_punct(l, i + 1, ':') do return m
		ret, ok2 := lex.peek_token(l, i + 2)
		if !ok2 do return m

		m.token.type = .custom
		m.token.custom_data = auto_cast L_Custom.fn
		m.token.str = strings.concatenate({ret.str, " ", name})
	}

	if m.token.type == .id && peek_punct(l, 1, ':') {
		if tok, ok := lex.peek_token(l, 2); ok && tok.type == .id {
			m.token.type = .custom
			m.token.custom_data = auto_cast L_Custom.var
		}
	}

	if tok, ok := lex.peek_token(l, 1); m.token.type == .id && tok.type == .assign {
		m.token.type = .custom
		m.token.custom_data = auto_cast L_Custom.aff
	}

	if tok, ok := lex.peek_token(l, 1);
	   m.token.type == .id && tok.type == .punct && tok.intlit == '(' {

		m.token.type = .custom
		m.token.custom_data = auto_cast L_Custom.fn_call
	}


	return m
}


VC_Tokens :: enum {
	none,
	integer,
	float,
	string_,
	id,
	fn,
	ret,
}

VC_Token :: struct {
	type: VC_Tokens,
	data: rawptr,
}

parse_file :: proc(l: ^lex.lexer, tk: ^[dynamic]VC_Token) -> bool {

	#partial switch l.token.type {
	case .custom:
		#partial switch cast(L_Custom)l.token.custom_data {

		}

	case:
		fmt.eprintfln(
			"unknown token type %s:%d:%d ({})",
			l.token.file,
			l.token.row,
			l.token.col,
			l.token.type,
		)
		return false
	}


	return true
}
