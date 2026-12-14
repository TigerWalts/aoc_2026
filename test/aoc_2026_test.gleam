import day1
import day2
import day3
import day4
import day5
import day6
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

const day3_maps = [
  #(
    "#.###
.##.#
##.##
.#.#.
.##.#",
    1,
  ),
  #(
    ".##..
.##.#
.....
#.##.
..##.",
    2,
  ),
  #(
    "#.#.#
.....
#.#.#
.....
#.#.#",
    5,
  ),
  #(
    "#####
#####
#####
#####
#####",
    30,
  ),
]

const day3_maps2 = [
  #(
    "#..#..#
.......
.......
#..#..#
.......
.......
#..#..#",
    6,
  ),
  #(
    "..#....
....#..
.#....#
...#...
#....#.
..#....
....#..",
    6,
  ),
  #(
    "#.###
.##.#
##.##
.#.#.
.##.#",
    5,
  ),
  #(
    "#######
#######
#######
#######
#######
#######
#######",
    196,
  ),
]

const day4_content =
  "rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???"

const day4_part2_content =
  "rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r"

const day5_content = "[9] [*9] [/2] [1->9] [oct] [bksp]"

const day6_content =
  "7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3"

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

pub fn day3_1_test() {
  list.each(day3_maps, fn(m_s) {
    assert m_s.1 == day3.part1(m_s.0)
  })
}

pub fn day3_2_test() {
  list.each(day3_maps2, fn(m_s) {
    assert m_s.1 == day3.part2(m_s.0)
  })
}

pub fn day4_1_test() {
  assert 16 == day4.part1(day4_content)
}

pub fn day4_2_test() {
  assert 16 == day4.part2(day4_part2_content)
}

pub fn day5_1_test() {
  assert 4268 == day5.part1(day5_content)
}

pub fn day5_2_test() {
  assert 35_332_647 == day5.part2(day5_content)
}

pub fn day6_1_test() {
  assert 6 == day6.part1(day6_content)
}
