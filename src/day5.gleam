import gleam/int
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

    "[*" <> rest -> parse_last_digit(rest, buttons, Multiply)

    "[/0]" <> _ -> panic as "Cannot divide by 0!"
    "[/" <> rest -> parse_last_digit(rest, buttons, Divide)

    "[0->" <> rest -> parse_last_digit(rest, buttons, Replace(0, _))
    "[1->" <> rest -> parse_last_digit(rest, buttons, Replace(1, _))
    "[2->" <> rest -> parse_last_digit(rest, buttons, Replace(2, _))
    "[3->" <> rest -> parse_last_digit(rest, buttons, Replace(3, _))
    "[4->" <> rest -> parse_last_digit(rest, buttons, Replace(4, _))
    "[5->" <> rest -> parse_last_digit(rest, buttons, Replace(5, _))
    "[6->" <> rest -> parse_last_digit(rest, buttons, Replace(6, _))
    "[7->" <> rest -> parse_last_digit(rest, buttons, Replace(7, _))
    "[8->" <> rest -> parse_last_digit(rest, buttons, Replace(8, _))
    "[9->" <> rest -> parse_last_digit(rest, buttons, Replace(9, _))

    "[" <> rest -> parse_last_digit(rest, buttons, Append)

    content ->
      panic as {
        "Unexpected next character: [start]"
        <> string.slice(content, 0, 16)
        <> "[...]"
      }
  }
}

fn parse_last_digit(
  content: String,
  buttons: List(Button),
  button_constructor: fn(Int) -> Button,
) -> List(Button) {
  case content {
    "0]" <> rest -> parse(rest, [button_constructor(0), ..buttons])
    "1]" <> rest -> parse(rest, [button_constructor(1), ..buttons])
    "2]" <> rest -> parse(rest, [button_constructor(2), ..buttons])
    "3]" <> rest -> parse(rest, [button_constructor(3), ..buttons])
    "4]" <> rest -> parse(rest, [button_constructor(4), ..buttons])
    "5]" <> rest -> parse(rest, [button_constructor(5), ..buttons])
    "6]" <> rest -> parse(rest, [button_constructor(6), ..buttons])
    "7]" <> rest -> parse(rest, [button_constructor(7), ..buttons])
    "8]" <> rest -> parse(rest, [button_constructor(8), ..buttons])
    "9]" <> rest -> parse(rest, [button_constructor(9), ..buttons])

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

    Replace(b, c) -> replace_digit(a, b, c)

    Octal -> octal_display(a)

    Backspace -> a / 10
  }
}

fn octal_display(number: Int) -> Int {
  case number / 8 {
    0 -> number

    prefix -> 10 * octal_display(prefix) + number % 8
  }
}

fn replace_digit(number: Int, from: Int, to: Int) -> Int {
  let digit = number % 10
  let digit = case digit == from {
    True -> to

    False -> digit
  }
  case number < 10 {
    True -> digit

    False -> 10 * replace_digit(number / 10, from, to) + digit
  }
}
