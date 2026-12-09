import gleam/dict.{type Dict}
import gleam/int
import gleam/option
import gleam/order

pub fn part1(content: String) -> Int {
  run(content, 0)
}

pub fn part2_a(content: String) -> Int {
  reprogram(content)
  |> run(0)
}

pub fn part2(content: String) -> Int {
  let #(program, repeats) =
    count(content, dict.new())
    |> reduce(["r", "v", "b", "g", "y", "o"], "", 0)

  { repeats * 6 } + run(program, 0)
}

fn run(program: String, distance: Int) -> Int {
  case program {
    "" | "\n" -> distance
    "r" <> rest -> next_waypoint(0, distance) |> run(rest, _)
    "o" <> rest -> next_waypoint(1, distance) |> run(rest, _)
    "y" <> rest -> next_waypoint(2, distance) |> run(rest, _)
    "g" <> rest -> next_waypoint(3, distance) |> run(rest, _)
    "b" <> rest -> next_waypoint(4, distance) |> run(rest, _)
    "v" <> rest -> next_waypoint(5, distance) |> run(rest, _)
    _ -> panic as { "Unexpected character: " <> program }
  }
}

fn next_waypoint(offset: Int, distance: Int) -> Int {
  let mod_6 = distance % 6

  case int.compare(offset, mod_6) {
    order.Lt -> distance + offset + 6 - mod_6
    order.Eq -> distance + 6
    order.Gt -> distance + offset - mod_6
  }
}

fn reprogram(program: String) -> String {
  count(program, dict.new())
  |> recompile(["r", "v", "b", "g", "y", "o"], "")
}

fn count(program: String, counter: Dict(String, Int)) -> Dict(String, Int) {
  case program {
    "" | "\n" -> counter
    "r" <> rest -> dict.upsert(counter, "r", increment) |> count(rest, _)
    "o" <> rest -> dict.upsert(counter, "o", increment) |> count(rest, _)
    "y" <> rest -> dict.upsert(counter, "y", increment) |> count(rest, _)
    "g" <> rest -> dict.upsert(counter, "g", increment) |> count(rest, _)
    "b" <> rest -> dict.upsert(counter, "b", increment) |> count(rest, _)
    "v" <> rest -> dict.upsert(counter, "v", increment) |> count(rest, _)
    _ -> panic as { "Unexpected character: " <> program }
  }
}

fn increment(value: option.Option(Int)) -> Int {
  case value {
    option.None -> 1

    option.Some(x) -> x + 1
  }
}

fn recompile(
  counts: Dict(String, Int),
  keys: List(String),
  into: String,
) -> String {
  case keys {
    [] -> into
    [key, ..rest] -> {
      case dict.get(counts, key) {
        Ok(count) ->
          append(into, key, count)
          |> recompile(counts, rest, _)

        Error(_) -> recompile(counts, rest, into)
      }
    }
  }
}

fn reduce(
  counts: Dict(String, Int),
  keys: List(String),
  program: String,
  repeats: Int,
) -> #(String, Int) {
  case keys {
    [] -> #(program, repeats)

    [key, ..rest] ->
      case dict.get(counts, key) {
        Ok(x) -> reduce(counts, rest, program <> key, repeats + x - 1)

        Error(_) -> reduce(counts, rest, program, repeats)
      }
  }
}

fn append(into: String, key: String, count: Int) -> String {
  case key, count {
    _, 0 -> into
    "r", 1 -> into <> "r"
    "r", 2 -> into <> "rr"
    "r", 3 -> into <> "rrr"
    "r", 4 -> into <> "rrrr"
    "r", _ -> append(into <> "rrrr", "r", count - 4)
    "o", 1 -> into <> "o"
    "o", 2 -> into <> "oo"
    "o", 3 -> into <> "ooo"
    "o", 4 -> into <> "oooo"
    "o", _ -> append(into <> "oooo", "o", count - 4)
    "y", 1 -> into <> "y"
    "y", 2 -> into <> "yy"
    "y", 3 -> into <> "yyy"
    "y", 4 -> into <> "yyyy"
    "y", _ -> append(into <> "yyyy", "y", count - 4)
    "g", 1 -> into <> "g"
    "g", 2 -> into <> "gg"
    "g", 3 -> into <> "ggg"
    "g", 4 -> into <> "gggg"
    "g", _ -> append(into <> "gggg", "g", count - 4)
    "b", 1 -> into <> "b"
    "b", 2 -> into <> "bb"
    "b", 3 -> into <> "bbb"
    "b", 4 -> into <> "bbbb"
    "b", _ -> append(into <> "bbbb", "b", count - 4)
    "v", 1 -> into <> "v"
    "v", 2 -> into <> "vv"
    "v", 3 -> into <> "vvv"
    "v", 4 -> into <> "vvvv"
    "v", _ -> append(into <> "vvvv", "v", count - 4)
    _, _ -> panic as "Unexpected count"
  }
}
