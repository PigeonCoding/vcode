package vcode

import lex "../libs/lexer"
import "core:fmt"
import "core:strings"

// Type_Id :: distinct u32

// Type_Kind :: enum {
// 	invalid,
// 	void,
// 	bool_,
// 	int_,
// 	float,
// 	ptr,
// 	array,
// 	record,
// 	fn,
// 	opaque,
// }

// Type :: struct {
// 	kind:     Type_Kind,
// 	size:     u32,
// 	align:    u32,

// 	// int
// 	bits:     u16,
// 	signed:   bool,

// 	// ptr / array
// 	elem:     Type_Id,
// 	count:    u64,

// 	// record/union
// 	fields:   []Field,
// 	is_union: bool,

// 	// fn
// 	params:   []Type_Id,
// 	ret:      Type_Id,
// 	variadic: bool,
// 	c_name:   string,
// }

// Field :: struct {
// 	name:   string,
// 	ty:     Type_Id,
// 	offset: u32,
// }


// base_type_to_qbe :: proc(s: string) -> qbe_types {
// 	switch s {
// 	case "void":
// 		return .void
// 	case "i32":
// 		return .I32
// 	case "i64":
// 		return .I64
// 	case "f32":
// 		return .F32
// 	case "f64":
// 		return .F64
// 	case:
// 		fmt.eprintfln("unkown base type (%s)", s)
// 		return .none
// 	}
// 	return .none
// }

// qbe_types :: enum {
// 	none,
// 	I32,
// 	I64,
// 	F32,
// 	F64,
// 	void,
// }

// qbe_types_str := []string{"", "w", "l", "s", "d", ""}

// parse_type :: proc(l: ^lex.lexer) -> int {

// 	if l.token.type == .id {

// 		switch l.token.str {
// 		case "i64":
// 			t: Type
// 			t.kind = .int_
// 			t.size = 64
// 			t.bits = 64
// 			t.signed = true
// 			append(&TT, t)
// 			return len(TT) - 1
// 		case:
// 			fmt.eprintfln("unknown type (%s)", l.token.str)
// 			return -1
// 		}


// 	}


// 	return -1
// }
