package vcode

import "core:fmt"

print_list :: proc(l: []$T) {
  for q in l {
    fmt.println(q)
  }
}