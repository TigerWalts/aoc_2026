import gleam/int
import gleam/list
import gleam/string

type Stripe {
  Illegible
  Readable(String)
}

pub fn part1(content: String) -> Int {
  parse(content, [], [])
  |> list.map(find_shortest_instruction_length)
  |> list.fold(0, int.add)
}

// pub fn part2(content: String) -> Int {
//   todo
// }

fn parse(
  content: String,
  barcode: List(Stripe),
  barcodes: List(List(Stripe)),
) -> List(List(Stripe)) {
  case content, barcode {
    "", [] -> list.reverse(barcodes)
    "", barcode -> [list.reverse(barcode), ..barcodes] |> list.reverse

    "\r\n" <> rest, barcode | "\n" <> rest, barcode ->
      parse(rest, [], [list.reverse(barcode), ..barcodes])

    "?" <> rest, barcode -> parse(rest, [Illegible, ..barcode], barcodes)
    "r" <> rest, barcode -> parse(rest, [Readable("r"), ..barcode], barcodes)
    "o" <> rest, barcode -> parse(rest, [Readable("o"), ..barcode], barcodes)
    "y" <> rest, barcode -> parse(rest, [Readable("y"), ..barcode], barcodes)
    "g" <> rest, barcode -> parse(rest, [Readable("g"), ..barcode], barcodes)
    "b" <> rest, barcode -> parse(rest, [Readable("b"), ..barcode], barcodes)
    "v" <> rest, barcode -> parse(rest, [Readable("v"), ..barcode], barcodes)

    _, _ ->
      panic as {
        "Unexpected nex character: [start]"
        <> string.slice(content, 0, 16)
        <> "[...]"
      }
  }
}

fn find_shortest_instruction_length(barcode: List(Stripe)) -> Int {
  let length = list.length(barcode)

  find_shortest_instruction_length_loop(barcode, [], barcode, 1, length)
}

fn find_shortest_instruction_length_loop(
  barcode: List(Stripe),
  head: List(Stripe),
  rest: List(Stripe),
  test_length: Int,
  max_length: Int,
) -> Int {
  case test_length == max_length, head, rest {
    True, _, _ -> test_length

    _, [], _ ->
      find_shortest_instruction_length_loop(
        barcode,
        list.take(barcode, test_length),
        list.drop(barcode, test_length),
        test_length,
        max_length,
      )

    _, _, [] -> test_length

    _, _, _ ->
      case compare_slices(head, list.take(rest, test_length)) {
        Ok(new_head) ->
          find_shortest_instruction_length_loop(
            barcode,
            new_head,
            list.drop(rest, test_length),
            test_length,
            max_length,
          )

        Error(Nil) ->
          find_shortest_instruction_length_loop(
            barcode,
            [],
            barcode,
            test_length + 1,
            max_length,
          )
      }
  }
}

fn compare_slices(
  head: List(Stripe),
  next: List(Stripe),
) -> Result(List(Stripe), Nil) {
  compare_slices_loop(head, next, [])
}

fn compare_slices_loop(
  head: List(Stripe),
  next: List(Stripe),
  new_head: List(Stripe),
) -> Result(List(Stripe), Nil) {
  case head, next {
    // data exhausted, no clashes so the head is 
    [], [] -> list.reverse(new_head) |> Ok

    // rest exhausted, assume b stripe is Illegible
    [a, ..rest_a], [] -> compare_slices_loop(rest_a, [], [a, ..new_head])

    [Illegible, ..rest_a], [Illegible, ..rest_b] ->
      compare_slices_loop(rest_a, rest_b, [Illegible, ..new_head])

    [Illegible, ..rest_a], [Readable(b), ..rest_b] ->
      compare_slices_loop(rest_a, rest_b, [Readable(b), ..new_head])

    [Readable(a), ..rest_a], [Illegible, ..rest_b] ->
      compare_slices_loop(rest_a, rest_b, [Readable(a), ..new_head])

    [Readable(a), ..rest_a], [Readable(b), ..rest_b] if a == b ->
      compare_slices_loop(rest_a, rest_b, [Readable(a), ..new_head])

    [Readable(_), ..], [Readable(_), ..] -> Error(Nil)

    [], [_, ..] -> panic as "Unreachable: head should never be shorter than rest"
  }
}
