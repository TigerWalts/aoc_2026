import gleam/int
import gleam/result
import gleam/set.{type Set}
import gleam/string

type Button {
  Append(Int)
  Multiply(Int)
  Divide(Int)
  Replace(Int, Int)
  Octal
  Backspace
}

pub fn part1(content: String) -> Int {
  let buttons = parse(content, [])
  generate_results(buttons, buttons, #(set.new(), 0), 1, 3, apply_normal)
  |> set.fold(0, int.add)
}

pub fn part2(content: String) -> Int {
  let buttons = parse(content, [])
  generate_results_no_max(buttons, buttons, #(set.new(), 0), apply_max_4_digits)
  |> set.fold(0, int.add)
}

fn parse(content: String, buttons: List(Button)) -> List(Button) {
  case content {
    "" -> buttons

    " " <> rest -> parse(rest, buttons)

    "[bksp]" <> rest -> parse(rest, [Backspace, ..buttons])

    "[oct]" <> rest -> parse(rest, [Octal, ..buttons])

    "[*0]" <> rest -> parse(rest, [Multiply(0), ..buttons])
    "[*1]" <> rest -> parse(rest, [Multiply(1), ..buttons])
    "[*2]" <> rest -> parse(rest, [Multiply(2), ..buttons])
    "[*3]" <> rest -> parse(rest, [Multiply(3), ..buttons])
    "[*4]" <> rest -> parse(rest, [Multiply(4), ..buttons])
    "[*5]" <> rest -> parse(rest, [Multiply(5), ..buttons])
    "[*6]" <> rest -> parse(rest, [Multiply(6), ..buttons])
    "[*7]" <> rest -> parse(rest, [Multiply(7), ..buttons])
    "[*8]" <> rest -> parse(rest, [Multiply(8), ..buttons])
    "[*9]" <> rest -> parse(rest, [Multiply(9), ..buttons])

    "[/0]" <> _ -> panic as "Cannot divide by 0!"
    "[/1]" <> rest -> parse(rest, [Divide(1), ..buttons])
    "[/2]" <> rest -> parse(rest, [Divide(2), ..buttons])
    "[/3]" <> rest -> parse(rest, [Divide(3), ..buttons])
    "[/4]" <> rest -> parse(rest, [Divide(4), ..buttons])
    "[/5]" <> rest -> parse(rest, [Divide(5), ..buttons])
    "[/6]" <> rest -> parse(rest, [Divide(6), ..buttons])
    "[/7]" <> rest -> parse(rest, [Divide(7), ..buttons])
    "[/8]" <> rest -> parse(rest, [Divide(8), ..buttons])
    "[/9]" <> rest -> parse(rest, [Divide(9), ..buttons])

    "[0]" <> rest -> parse(rest, [Append(0), ..buttons])
    "[1]" <> rest -> parse(rest, [Append(1), ..buttons])
    "[2]" <> rest -> parse(rest, [Append(2), ..buttons])
    "[3]" <> rest -> parse(rest, [Append(3), ..buttons])
    "[4]" <> rest -> parse(rest, [Append(4), ..buttons])
    "[5]" <> rest -> parse(rest, [Append(5), ..buttons])
    "[6]" <> rest -> parse(rest, [Append(6), ..buttons])
    "[7]" <> rest -> parse(rest, [Append(7), ..buttons])
    "[8]" <> rest -> parse(rest, [Append(8), ..buttons])
    "[9]" <> rest -> parse(rest, [Append(9), ..buttons])

    "[0->" <> rest -> parse_replacement(rest, 0, buttons)
    "[1->" <> rest -> parse_replacement(rest, 1, buttons)
    "[2->" <> rest -> parse_replacement(rest, 2, buttons)
    "[3->" <> rest -> parse_replacement(rest, 3, buttons)
    "[4->" <> rest -> parse_replacement(rest, 4, buttons)
    "[5->" <> rest -> parse_replacement(rest, 5, buttons)
    "[6->" <> rest -> parse_replacement(rest, 6, buttons)
    "[7->" <> rest -> parse_replacement(rest, 7, buttons)
    "[8->" <> rest -> parse_replacement(rest, 8, buttons)
    "[9->" <> rest -> parse_replacement(rest, 9, buttons)

    content ->
      panic as {
        "Unexpected next character: [start]"
        <> string.slice(content, 0, 16)
        <> "[...]"
      }
  }
}

fn parse_replacement(
  content: String,
  match: Int,
  buttons: List(Button),
) -> List(Button) {
  case content {
    "0]" <> rest -> parse(rest, [Replace(match, 0), ..buttons])
    "1]" <> rest -> parse(rest, [Replace(match, 1), ..buttons])
    "2]" <> rest -> parse(rest, [Replace(match, 2), ..buttons])
    "3]" <> rest -> parse(rest, [Replace(match, 3), ..buttons])
    "4]" <> rest -> parse(rest, [Replace(match, 4), ..buttons])
    "5]" <> rest -> parse(rest, [Replace(match, 5), ..buttons])
    "6]" <> rest -> parse(rest, [Replace(match, 6), ..buttons])
    "7]" <> rest -> parse(rest, [Replace(match, 7), ..buttons])
    "8]" <> rest -> parse(rest, [Replace(match, 8), ..buttons])
    "9]" <> rest -> parse(rest, [Replace(match, 9), ..buttons])

    content ->
      panic as {
        "Unexpected next character: [start]"
        <> string.slice(content, 0, 16)
        <> "[...]"
      }
  }
}

fn generate_results(
  buttons: List(Button),
  rest_buttons: List(Button),
  set_acc: #(Set(Int), Int),
  from: Int,
  to: Int,
  apply: fn(Int, Button) -> Int,
) -> Set(Int) {
  case from > to, rest_buttons {
    True, _ -> set_acc.0

    False, [] -> set_acc.0

    False, [button, ..rest_buttons] -> {
      let new_acc = apply(set_acc.1, button)
      let new_set = set.insert(set_acc.0, new_acc)
      let new_set =
        generate_results(
          buttons,
          buttons,
          #(new_set, new_acc),
          from + 1,
          to,
          apply,
        )
      generate_results(
        buttons,
        rest_buttons,
        #(new_set, set_acc.1),
        from,
        to,
        apply,
      )
    }
  }
}

fn generate_results_no_max(
  buttons: List(Button),
  rest_buttons: List(Button),
  set_acc: #(Set(Int), Int),
  apply: fn(Int, Button) -> Int,
) -> Set(Int) {
  let results_set = set_acc.0
  let acc = set_acc.1
  case rest_buttons {
    [] -> results_set

    [button, ..rest_buttons] -> {
      let new_acc = apply(acc, button)
      case set.contains(results_set, new_acc) {
        True -> generate_results_no_max(buttons, rest_buttons, set_acc, apply)

        False -> {
          let new_set = set.insert(results_set, new_acc)
          let new_set =
            generate_results_no_max(
              buttons,
              buttons,
              #(new_set, new_acc),
              apply,
            )
          generate_results_no_max(buttons, rest_buttons, #(new_set, acc), apply)
        }
      }
    }
  }
}

fn apply_max_4_digits(a: Int, button: Button) -> Int {
  let result = apply_normal(a, button)
  case result > 9999 {
    False -> result

    True -> a
  }
}

fn apply_normal(a: Int, button: Button) -> Int {
  case button {
    Append(b) -> { a * 10 } + b

    Multiply(b) -> a * b

    Divide(b) -> a / b

    Replace(b, c) ->
      string.replace(int.to_string(a), int.to_string(b), int.to_string(c))
      |> int.parse
      |> result.unwrap(0)

    Octal -> int.to_base8(a) |> int.parse |> result.unwrap(0)

    Backspace -> a / 10
  }
}
