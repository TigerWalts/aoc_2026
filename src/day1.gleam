import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option
import gleam/order

pub fn part1(content: String) -> Int {
  parse(content, 0, [])
  |> count(dict.new())
  |> dict.to_list
  |> list.sort(sort_pair_by_second_int_desc)
  |> list.take(3)
  |> list.fold(1, fn(acc, next) { acc * next.0 })
}

pub fn part2(content: String) -> Int {
  parse(content, 0, [])
  |> count(dict.new())
  |> dict.to_list
  |> list.sort(sort_pair_by_second_int_asc)
  |> list.take(3)
  |> list.fold(1, fn(acc, next) { acc * next.0 })
}

fn sort_pair_by_second_int_desc(a: #(Int, Int), b: #(Int, Int)) -> order.Order {
  int.compare(b.1, a.1)
}

fn sort_pair_by_second_int_asc(a: #(Int, Int), b: #(Int, Int)) -> order.Order {
  int.compare(a.1, b.1)
}

fn parse(content: String, acc: Int, into: List(Int)) -> List(Int) {
  case content, acc {
    "", 0 -> into

    "", _ -> [acc, ..into]

    "\n" <> rest, _ -> parse(rest, 0, [acc, ..into])

    "0" <> rest, _ -> parse(rest, acc * 10, into)
    "1" <> rest, _ -> parse(rest, { acc * 10 } + 1, into)
    "2" <> rest, _ -> parse(rest, { acc * 10 } + 2, into)
    "3" <> rest, _ -> parse(rest, { acc * 10 } + 3, into)
    "4" <> rest, _ -> parse(rest, { acc * 10 } + 4, into)
    "5" <> rest, _ -> parse(rest, { acc * 10 } + 5, into)
    "6" <> rest, _ -> parse(rest, { acc * 10 } + 6, into)
    "7" <> rest, _ -> parse(rest, { acc * 10 } + 7, into)
    "8" <> rest, _ -> parse(rest, { acc * 10 } + 8, into)
    "9" <> rest, _ -> parse(rest, { acc * 10 } + 9, into)
    c, _ -> panic as { "unexpected character: " <> c }
  }
}

fn count(ids: List(Int), counts: Dict(Int, Int)) -> Dict(Int, Int) {
  case ids {
    [] -> counts

    [id, ..rest] -> dict.upsert(counts, id, increment) |> count(rest, _)
  }
}

fn increment(value: option.Option(Int)) -> Int {
  case value {
    option.None -> 1

    option.Some(x) -> x + 1
  }
}
