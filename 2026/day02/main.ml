let read_input filename =
  In_channel.with_open_text filename In_channel.input_lines

let color_index c =
  match c with
  | 'r' -> 0
  | 'o' -> 1
  | 'y' -> 2
  | 'g' -> 3
  | 'b' -> 4
  | 'v' -> 5
  | _ -> failwith "nuh uh"

let dist a b = ((b - a + 5) mod 6) + 1

let part1 s =
  let pos = ref 0 in
  let total = ref 0 in
  for i = 0 to String.length s - 1 do
    let t = color_index s.[i] in
    total := !total + dist !pos t;
    pos := t
  done;
  !total

let part2 s =
  let counts = Array.make 6 0 in
  for i = 0 to String.length s - 1 do
    let c = color_index s.[i] in
    counts.(c) <- counts.(c) + 1
  done;

  let pos = ref 0 in
  let rec go n total =
    if n = 0 then total
    else begin
      let best = ref (-1) in
      let bestd = ref 0 in
      for i = 0 to 5 do
        if counts.(i) > 0 && dist !pos i > !bestd then begin
          bestd := dist !pos i;
          best := i
        end
      done;

      counts.(!best) <- counts.(!best) - 1;
      pos := !best;
      go (n - 1) (total + !bestd)
    end
  in
  go (String.length s) 0

let () =
  let line = String.trim (List.hd (read_input "input.txt")) in
  Printf.printf "Part 1: %d\n" (part1 line);
  Printf.printf "Part 2: %d\n" (part2 line)
