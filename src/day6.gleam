import gleam/dict.{type Dict}
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/pair
import gleam/result
import gleam/set
import gleam/string

type ParseState {
  Key(Int)
  Value(Int, Int, List(Int))
}

pub fn part1(content: String) -> Int {
  parse(content, dict.new(), Key(0))
  |> entries_to_pairs
  |> combine(dict.new())
  |> dict_partition(fn(_, value) { list.length(value) < 4 })
  |> partion_on_outer_edges
}

fn parse(
  content: String,
  entries: Dict(Int, List(Int)),
  state: ParseState,
) -> Dict(Int, List(Int)) {
  case content, state {
    "", Key(0) -> entries

    "", Value(id, acc, ids) -> dict.insert(entries, id, [acc, ..ids])

    "\n" <> rest, Value(id, acc, ids) | "\r\n" <> rest, Value(id, acc, ids) ->
      dict.insert(entries, id, [acc, ..ids]) |> parse(rest, _, Key(0))

    _, Key(x) -> parse_number(content, entries, Key(x))

    _, Value(key, x, ids) -> parse_number(content, entries, Value(key, x, ids))
  }
}

fn parse_number(
  content: String,
  entries: Dict(Int, List(Int)),
  parse_state: ParseState,
) -> Dict(Int, List(Int)) {
  case parse_state, content {
    Key(x), "-" <> rest -> parse(rest, entries, Value(x, 0, []))

    Key(x), "0" <> rest -> parse(rest, entries, Key(x * 10))
    Key(x), "1" <> rest -> parse(rest, entries, Key({ x * 10 } + 1))
    Key(x), "2" <> rest -> parse(rest, entries, Key({ x * 10 } + 2))
    Key(x), "3" <> rest -> parse(rest, entries, Key({ x * 10 } + 3))
    Key(x), "4" <> rest -> parse(rest, entries, Key({ x * 10 } + 4))
    Key(x), "5" <> rest -> parse(rest, entries, Key({ x * 10 } + 5))
    Key(x), "6" <> rest -> parse(rest, entries, Key({ x * 10 } + 6))
    Key(x), "7" <> rest -> parse(rest, entries, Key({ x * 10 } + 7))
    Key(x), "8" <> rest -> parse(rest, entries, Key({ x * 10 } + 8))
    Key(x), "9" <> rest -> parse(rest, entries, Key({ x * 10 } + 9))

    Value(id, x, ids), "\n" <> rest | Value(id, x, ids), "\r\n" <> rest ->
      parse(rest, dict.insert(entries, id, [x, ..ids]), Key(0))

    Value(id, x, ids), "," <> rest ->
      parse(rest, entries, Value(id, 0, [x, ..ids]))

    Value(id, x, ids), "0" <> rest ->
      parse(rest, entries, Value(id, x * 10, ids))
    Value(id, x, ids), "1" <> rest ->
      parse(rest, entries, Value(id, { x * 10 } + 1, ids))
    Value(id, x, ids), "2" <> rest ->
      parse(rest, entries, Value(id, { x * 10 } + 2, ids))
    Value(id, x, ids), "3" <> rest ->
      parse(rest, entries, Value(id, { x * 10 } + 3, ids))
    Value(id, x, ids), "4" <> rest ->
      parse(rest, entries, Value(id, { x * 10 } + 4, ids))
    Value(id, x, ids), "5" <> rest ->
      parse(rest, entries, Value(id, { x * 10 } + 5, ids))
    Value(id, x, ids), "6" <> rest ->
      parse(rest, entries, Value(id, { x * 10 } + 6, ids))
    Value(id, x, ids), "7" <> rest ->
      parse(rest, entries, Value(id, { x * 10 } + 7, ids))
    Value(id, x, ids), "8" <> rest ->
      parse(rest, entries, Value(id, { x * 10 } + 8, ids))
    Value(id, x, ids), "9" <> rest ->
      parse(rest, entries, Value(id, { x * 10 } + 9, ids))

    _, content ->
      panic as {
        "Unexpected next character: [start]"
        <> string.slice(content, 0, 16)
        <> "[...]"
      }
  }
}

fn entries_to_pairs(entries: Dict(Int, List(Int))) -> List(#(Int, Int)) {
  dict.to_list(entries)
  |> list.flat_map(fn(entry) {
    let #(key, values) = entry
    list.fold(values, [], fn(acc, to) { [#(key, to), ..acc] })
  })
}

fn combine(
  pairs: List(#(Int, Int)),
  grid: Dict(Int, List(Int)),
) -> Dict(Int, List(Int)) {
  case pairs {
    [] -> grid

    [#(a, b), ..rest] -> {
      grid
      |> dict.upsert(a, set_or_prepend_id(_, b))
      |> dict.upsert(b, set_or_prepend_id(_, a))
      |> combine(rest, _)
    }
  }
}

fn set_or_prepend_id(maybe_list: Option(List(Int)), x: Int) -> List(Int) {
  case maybe_list {
    None -> [x]

    Some(xs) -> [x, ..xs] |> list.unique
  }
}

fn partion_on_outer_edges(
  outer_inner: #(Dict(Int, List(Int)), Dict(Int, List(Int))),
) -> Int {
  let #(outer, inner) = outer_inner
  case dict.size(inner) {
    0 -> panic

    1 -> dict.keys(inner) |> list.first |> result.unwrap(-1)

    _ -> {
      let ids = dict.values(outer) |> list.flatten |> set.from_list

      dict_partition(inner, fn(key, _) { set.contains(ids, key) })
      |> partion_on_outer_edges
    }
  }
}

fn dict_partition(
  from data: Dict(a, b),
  with categorise: fn(a, b) -> Bool,
) -> #(Dict(a, b), Dict(a, b)) {
  dict.fold(data, #(dict.new(), dict.new()), fn(acc, key, value) {
    case categorise(key, value) {
      True -> pair.map_first(acc, dict.insert(_, key, value))

      False -> pair.map_second(acc, dict.insert(_, key, value))
    }
  })
}
