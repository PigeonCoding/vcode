package vcode

import "core:time"
import flag "../libs/flags"
import lex "../libs/lexer"
import qbe "../libs/qbe"
import "core:fmt"
import "core:os"
import "core:strings"

usage :: proc(program: string, cont: ^flag.flag_container) {
	fmt.eprintfln("Usage: %s [OPTIONS] file.vc", program)
	fmt.eprintln("OPTIONS:")
	flag.print_usage(cont)
}

main :: proc() {
	cont: flag.flag_container
	cont.flags_map = make(map[string]^flag.flag_t)
	cont.skip_pogram_name = true

	flag.add_flag(&cont, "help", false, "Print this help to stdout and exit with 0")
	flag.check_flags(&cont)

	help := false
	if v := flag.get_flag_value(&cont, "help"); v != nil {
		help = (cast(^bool)v)^
		usage(os.args[0], &cont)
	}

	if help {
		usage(os.args[0], &cont)
		return
	}

	l: lex.lexer

	for file in cont.remaining {
		lexed: [dynamic]lex.token
		l = lex.init_lexer(file)
		l.custom = lexer_custom

		for next_token(&l) {
			if !make_quads(&l) {
				os.exit(1)
			}
		}

		fmt.println("--------")
		print_list(quads[:])
		print_list(LUT[:])

		// fmt.println(string(sb.buf[:]))
		// if e := qbe.compile_to_builder(string(sb.buf[:]), &out); e != .None {
		// 	fmt.eprintln("error compiling qbe IL", e)
		// 	os.exit(1)
		// }

		// fmt.println("--------")

		// fmt.println(string(out.buf[:]))

	}

}
