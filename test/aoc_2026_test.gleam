import day1
import day2
import gleam/list
import gleeunit

const day1_content =
  "57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76"

const day2_programs = [
  #("roygbv", 11),
  #("vbgyor", 30),
  #("vvvvvv", 35),
]

const day2_programs2 = [
  #("rybryb", 32),
  #("vrvbvg", 33),
  #("groovyyoyo", 55),
  #("roygbvroygbvroygbv", 103),
]

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn day1_1_test() {
  assert 186_276 == day1.part1(day1_content)
}

pub fn day1_2_test() {
  assert 193_050 == day1.part2(day1_content)
}

pub fn day2_1_test() {
  list.each(day2_programs, fn(p_d) {
    assert p_d.1 == day2.part1(p_d.0)
  })
}

pub fn day2_2_test() {
  list.each(day2_programs2, fn(p_d) {
    assert p_d.1 == day2.part2(p_d.0)
  })
}
