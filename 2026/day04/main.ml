let read_input filename =
  In_channel.with_open_text filename In_channel.input_lines

let works s p =
  let n = String.length s in
  let rec column j seen =
    if j >= n then true
    else
      match s.[j], seen with
      | '?', _ -> column (j + p) seen
      | c, None -> column (j + p) (Some c)
      | c, Some d -> c = d && column (j + p) seen
  in
  let rec all i = i >= p || (column i None && all (i + 1)) in
  all 0

let min_instr s =
  let rec find p = if works s p then p else find (p + 1) in
  find 1

let part1 lines =
  lines |> List.map min_instr |> List.fold_left ( + ) 0

let part2 lines = min_instr (String.concat "" lines)

let () =
  let lines =
    read_input "input.txt"
    |> List.map String.trim
    |> List.filter (( <> ) "")
  in
  Printf.printf "Part 1: %d\n" (part1 lines);
  Printf.printf "Part 2: %d\n" (part2 lines)
