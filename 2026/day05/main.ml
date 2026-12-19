module IS = Set.Make (Int)

let read_input filename =
  In_channel.with_open_text filename In_channel.input_lines

let parse tok =
  let body = String.sub tok 1 (String.length tok - 2) in
  let arg () = int_of_string (String.sub body 1 (String.length body - 1)) in
  match body with
  | "oct" -> fun v -> int_of_string (Printf.sprintf "%o" v)
  | "bksp" -> fun v -> v / 10
  | _ when body.[0] = '*' -> let a = arg () in fun v -> v * a
  | _ when body.[0] = '/' -> let a = arg () in fun v -> v / a
  | _ when String.contains body '>' ->
      let a = body.[0] in
      let b = String.make 1 body.[String.length body - 1] in
      fun v ->
        string_of_int v
        |> String.split_on_char a
        |> String.concat b
        |> int_of_string
  | _ -> fun v -> int_of_string (string_of_int v ^ body)

let step buttons set =
  IS.fold
    (fun v acc -> List.fold_left (fun acc f -> IS.add (f v) acc) acc buttons)
    set set

let part1 buttons =
  IS.singleton 0
  |> step buttons
  |> step buttons
  |> step buttons
  |> IS.elements
  |> List.fold_left ( + ) 0

let limit f v =
  let r = f v in
  if r > 9999 then v else r

let part2 buttons =
  let buttons = List.map limit buttons in
  let rec fix set =
    let next = step buttons set in
    if IS.equal next set then set else fix next
  in
  IS.singleton 0
  |> fix
  |> IS.elements
  |> List.fold_left ( + ) 0

let () =
  let buttons =
    read_input "input.txt"
    |> String.concat " "
    |> String.split_on_char ' '
    |> List.map String.trim
    |> List.filter (( <> ) "")
    |> List.map parse
  in
  Printf.printf "Part 1: %d\n" (part1 buttons);
  Printf.printf "Part 2: %d\n" (part2 buttons)
