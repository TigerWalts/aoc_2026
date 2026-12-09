import argv
import day1
import day2
import simplifile

pub fn main() -> Nil {
  case argv.load().arguments {
    ["day1", "part1"] ->
      get_file_content("input/day1.txt") |> day1.part1 |> echo
    ["day1", "part2"] ->
      get_file_content("input/day1.txt") |> day1.part2 |> echo
    ["day2", "part1"] ->
      get_file_content("input/day2.txt") |> day2.part1 |> echo
    ["day2", "part2"] ->
      get_file_content("input/day2.txt") |> day2.part2 |> echo
    _ -> panic as "Expected a day arg and a part arg, e.g. 'day1 part1'"
  }

  Nil
}

fn get_file_content(filepath: String) -> String {
  let assert Ok(content) = simplifile.read(from: filepath)
  content
}
