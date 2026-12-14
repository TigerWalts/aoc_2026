import argv
import day1
import day2
import day3
import day4
import day5
import day6
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/pair
import gleam/string
import simplifile

const callables = [
  #(["day1", "part1"], #("input/day1.txt", day1.part1)),
  #(["day1", "part2"], #("input/day1.txt", day1.part2)),
  #(["day2", "part1"], #("input/day2.txt", day2.part1)),
  #(["day2", "part2"], #("input/day2.txt", day2.part2)),
  #(["day2", "part2_a"], #("input/day2.txt", day2.part2_a)),
  #(["day3", "part1"], #("input/day3.txt", day3.part1)),
  #(["day3", "part1_a"], #("input/day3.txt", day3.part1_a)),
  #(["day3", "part2"], #("input/day3.txt", day3.part2)),
  #(["day3", "part2_a"], #("input/day3.txt", day3.part2_a)),
  #(["day4", "part1"], #("input/day4.txt", day4.part1)),
  #(["day4", "part2"], #("input/day4.txt", day4.part2)),
  #(["day5", "part1"], #("input/day5.txt", day5.part1)),
  #(["day5", "part2"], #("input/day5.txt", day5.part2)),
  #(["day6", "part1"], #("input/day6.txt", day6.part1)),
]

fn get_callables() -> Dict(List(String), #(String, fn(String) -> Int)) {
  dict.from_list(callables)
}

fn callables_to_string(indent: String) -> String {
  callables
  |> list.map(fn(args_data) {
    indent <> { pair.first(args_data) |> string.join(" ") }
  })
  |> string.join("\n")
}

pub fn main() -> Nil {
  case dict.get(get_callables(), argv.load().arguments) {
    Ok(#(file, func)) ->
      { { get_file_content(file) |> func |> int.to_string } <> "\n" }
      |> io.print
    Error(_) ->
      io.print(
        "Expected a day arg and a part arg, e.g. 'day1 part1':\n"
        <> callables_to_string("  ")
        <> "\n",
      )
  }

  Nil
}

fn get_file_content(filepath: String) -> String {
  case simplifile.read(from: filepath) {
    Ok(content) -> content

    Error(_) -> panic as { "Failed to read file: " <> filepath <> "\n" }
  }
}
