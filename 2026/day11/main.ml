let read_input filename =
  In_channel.with_open_text filename In_channel.input_lines

type op = Add of int | Sub of int
type cond = Always | Lt of int | Gt of int

let parse line =
  let op, rest =
    match String.split_on_char ' ' line with
    | "acc" :: "=" :: "acc" :: "+" :: x :: rest -> (Add (int_of_string x), rest)
    | "acc" :: "=" :: x :: "-" :: "acc" :: rest -> (Sub (int_of_string x), rest)
    | _ -> assert false
  in
  match rest with
  | [ "if"; "acc"; "<"; y ] -> (op, Lt (int_of_string y))
  | [ "if"; "acc"; ">"; y ] -> (op, Gt (int_of_string y))
  | _ -> (op, Always)

let run acc (op, cond) =
  let holds =
    match cond with Always -> true | Lt y -> acc < y | Gt y -> acc > y
  in
  match op with
  | Add x when holds -> acc + x
  | Sub x when holds -> x - acc
  | _ -> acc

let part1 program = List.fold_left run 2026 program
let inf = max_int / 4

let clip (a, b) s =
  List.filter_map
    (fun (lo, hi) ->
      let lo = max lo a and hi = min hi b in
      if lo <= hi then Some (lo, hi) else None)
    s

let merge s =
  List.fold_left
    (fun acc (lo, hi) ->
      match acc with
      | (plo, phi) :: rest when lo <= phi + 1 -> (plo, max phi hi) :: rest
      | _ -> (lo, hi) :: acc)
    [] (List.sort compare s)
  |> List.rev

let back s (op, cond) =
  let moved =
    match op with
    | Add x -> List.map (fun (lo, hi) -> (lo - x, hi - x)) s
    | Sub x -> List.map (fun (lo, hi) -> (x - hi, x - lo)) s
  in
  let ran, skipped =
    match cond with
    | Always -> ((-inf, inf), (1, 0))
    | Lt y -> ((-inf, y - 1), (y, inf))
    | Gt y -> ((y + 1, inf), (-inf, y))
  in
  merge (clip ran moved @ clip skipped s)

let part2 program =
  List.fold_left back [ (2026, 2026) ] (List.rev program)
  |> List.fold_left (fun n (lo, hi) -> n + hi - lo + 1) 0

let () =
  let program =
    read_input "input.txt" |> List.map String.trim
    |> List.filter (( <> ) "")
    |> List.map parse
  in
  Printf.printf "Part 1: %d\n" (part1 program);
  Printf.printf "Part 2: %d\n" (part2 program)
