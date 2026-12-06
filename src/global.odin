package vcode

import "core:fmt"

qbe_types :: enum {
	none,
	I8,
	I16,
	I32,
	I64,
	F32,
	F64,
	void,
}

base_type_to_qbe :: proc(s: string) -> qbe_types {
	switch s {
	case "void":
		return .void
	case "i8":
		return .I8
	case "i16":
		return .I16
	case "i32":
		return .I32
	case "i64":
		return .I64
	case "f32":
		return .F32
	case "f64":
		return .F64
	case:
		fmt.eprintfln("unkown base type (%s)", s)
		return .none
	}
	return .none
}
