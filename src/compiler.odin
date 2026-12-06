package vcode

import lex "../libs/lexer"
import "core:fmt"
import "core:strings"






compile_to_qbe :: proc(l: ^lex.lexer, out: ^strings.Builder) -> bool {
	// #partial switch l.token.type {
	// case .custom:
	// 	#partial switch cast(L_Custom)l.token.custom_data {
	// 	case .ret:
	// 		if !lex.get_token(l) do return false
	// 		// args
	// 		assert(l.token.type == .intlit, "have not implemented returning non int const values")
	// 		fmt.sbprintf(out, "  ret %d\n", l.token.intlit)
	// 		if !lex.get_token(l) do return false
	// 		return true

	// 	case .fn:
	// 		deconstruct := strings.split(l.token.str, " ")
	// 		assert(
	// 			len(deconstruct) == 2,
	// 			"when the fn was found it did not find the name and type for some reason",
	// 		)
	// 		type := deconstruct[0]

	// 		name := deconstruct[1]
	// 		fmt.sbprintf(
	// 			out,
	// 			"export function %s $%s(",
	// 			qbe_types_str[base_type_to_qbe(type)],
	// 			name,
	// 		)
	// 		// s := len(out.buf)

	// 		if !lex.get_token(l) do return false
	// 		if !lex.get_token(l) do return false
	// 		if !lex.get_token(l) do return false
	// 		if !lex.get_token(l) do return false
	// 		assert(l.token.intlit == '(', "no '(' found after fn")
	// 		if !lex.get_token(l) do return false

	// 		for !(l.token.type == .punct && l.token.intlit == ')') {
	// 			if l.token.type != .id {
	// 				fmt.eprintln("expected id after (")
	// 				return false
	// 			}

	// 			name := l.token.str
	// 			if !lex.get_token(l) do return false
	// 			assert(l.token.intlit == ':', "expected : after arg name")
	// 			if !lex.get_token(l) do return false
	// 			t := parse_type(l, out)
	// 			if t == .none do return false

	// 			fmt.sbprintf(out, " %s %%%s, ", qbe_types_str[t], name)

	// 			if !lex.get_token(l) do return false
	// 			if l.token.intlit == ',' do if !lex.get_token(l) do return false
	// 		}


	// 		assert(l.token.intlit == ')', "heven't implemented function argument parsing")
	// 		if !lex.get_token(l) do return false
	// 		if !lex.get_token(l) do return false
	// 		if !lex.get_token(l) do return false
	// 		fmt.sbprintf(out, ") ")

	// 		fmt.sbprintf(out, "{{\n@start\n")

	// 		if !compile_to_qbe(l, out) do return false

	// 		fmt.sbprintf(out, "}\n")
	// 		return true
	// 	case:
	// 		fmt.eprintfln("unknown custom token type ({})", cast(L_Custom)l.token.custom_data)
	// 		return false
	// 	}
	// case .punct:
	// 	if l.token.intlit == '{' {
	// 		if !lex.get_token(l) do return false
	// 		for !(l.token.type == .punct && l.token.intlit == '}') {
	// 			if !compile_to_qbe(l, out) do return false
	// 		}
	// 	}
	// 	return true

	// case:
	// 	fmt.eprintfln("unknown token type ({})", l.token.type)
	// 	return false
	// }


	return true
}
