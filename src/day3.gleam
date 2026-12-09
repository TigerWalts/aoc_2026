import gleam/bool
import gleam/int
import gleam/list
import gleam/set.{type Set}

pub fn part1(content: String) -> Int {
  let #(trees, width, height) =
    build_tree_set(content, #(set.new(), 0, 0), 0, 0)
  count_squares(trees, width, height)
}

pub fn part2(content: String) -> Int {
  let #(trees, width, height) =
    build_tree_set(content, #(set.new(), 0, 0), 0, 0)
  count_squares_2(trees, width, height)
}

fn build_tree_set(
  map: String,
  acc: #(Set(#(Int, Int)), Int, Int),
  width: Int,
  height: Int,
) -> #(Set(#(Int, Int)), Int, Int) {
  case map, acc {
    "", _ -> acc

    "\n" <> rest, _ -> build_tree_set(rest, acc, 0, height + 1)

    "#" <> rest, #(trees, max_width, max_height) -> {
      let trees = set.insert(trees, #(width, height))
      build_tree_set(
        rest,
        #(trees, int.max(width, max_width), int.max(height, max_height)),
        width + 1,
        height,
      )
    }

    "." <> rest, #(trees, max_width, max_height) ->
      build_tree_set(
        rest,
        #(trees, int.max(width, max_width), int.max(height, max_height)),
        width + 1,
        height,
      )

    _, _ -> panic
  }
}

fn count_squares(trees: Set(#(Int, Int)), width: Int, height: Int) -> Int {
  set.to_list(trees)
  |> list.fold(0, fn(acc, tree) {
    let #(x, y) = tree
    count_squares_for_a_tree(trees, tree, int.min(width - x, height - y), acc)
  })
}

fn count_squares_for_a_tree(
  trees: Set(#(Int, Int)),
  tree: #(Int, Int),
  s: Int,
  acc: Int,
) -> Int {
  let #(x, y) = tree
  case s {
    0 -> acc

    s ->
      case
        list.all(
          [
            #(x + s, y),
            #(x, y + s),
            #(x + s, y + s),
          ],
          fn(t) { set.contains(trees, t) },
        )
      {
        False -> count_squares_for_a_tree(trees, tree, s - 1, acc)

        True -> count_squares_for_a_tree(trees, tree, s - 1, acc + 1)
      }
  }
}

fn count_squares_2(trees: Set(#(Int, Int)), width: Int, height: Int) -> Int {
  set.to_list(trees)
  |> list.fold(0, fn(acc, tree) {
    count_rotated_squares_for_a_tree(trees, tree, 1, 0, width, height, acc)
  })
}

fn count_rotated_squares_for_a_tree(
  trees: Set(#(Int, Int)),
  tree: #(Int, Int),
  component_a: Int,
  component_b: Int,
  max_width: Int,
  max_height: Int,
  acc: Int,
) -> Int {
  let #(x, y) = tree
  let b_too_big = bool.or(component_b + y + 1 > max_height, x - component_b < 0)
  let a_too_big = component_a + x > max_width
  let a_b_too_big = component_a + component_b > max_height

  case b_too_big, a_too_big, a_b_too_big {
    True, _, _ -> acc

    _, True, _ | _, _, True ->
      count_rotated_squares_for_a_tree(
        trees,
        tree,
        1,
        component_b + 1,
        max_width,
        max_height,
        acc,
      )

    _, _, _ ->
      case
        list.all(
          [
            #(x + component_a, y + component_b),
            #(x - component_b, y + component_a),
            #(x + component_a - component_b, y + component_a + component_b),
          ],
          fn(t) { set.contains(trees, t) },
        )
      {
        True -> acc + 1

        False -> acc
      }
      |> count_rotated_squares_for_a_tree(
        trees,
        tree,
        component_a + 1,
        component_b,
        max_width,
        max_height,
        _,
      )
  }
}
