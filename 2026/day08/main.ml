let read_input filename =
  In_channel.with_open_text filename In_channel.input_lines

let last line = String.split_on_char ' ' line |> List.rev |> List.hd

let rec at seed p =
  let s = String.length seed in
  if p <= s then seed.[p - 1]
  else begin
    let n = ref (int_of_float (sqrt (2. *. float_of_int (p - s)))) in
    while s + (!n * (!n + 1) / 2) < p do incr n done;
    while s + ((!n - 1) * !n / 2) >= p do decr n done;
    let before = s + ((!n - 1) * !n / 2) in
    at seed ((2 * !n) - (p - before))
  end

let pass seed start len = String.init len (fun i -> at seed (start + i))

let part1 seed start len = pass seed start len
let part2 seed start len = pass seed (start + 100000000000000) len

let () =
  let lines =
    read_input "input.txt"
    |> List.map String.trim
    |> List.filter (( <> ) "")
    |> List.map last
  in
  match lines with
  | [ seed; start; len ] ->
      let start = int_of_string start and len = int_of_string len in
      Printf.printf "Part 1: %s\n" (part1 seed start len);
      Printf.printf "Part 2: %s\n" (part2 seed start len)
  | _ -> assert false
