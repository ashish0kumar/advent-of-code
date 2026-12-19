let read_input filename =
  In_channel.with_open_text filename In_channel.input_lines

let regions lines =
  let close cur acc =
    if cur = [] then acc else Array.of_list (List.rev cur) :: acc
  in
  let cur, acc =
    List.fold_left
      (fun (cur, acc) line ->
        match String.trim line with
        | "" -> ([], close cur acc)
        | l -> (l :: cur, acc))
      ([], []) lines
  in
  List.rev (close cur acc)

let find ch g =
  let w = String.length g.(0) and acc = ref [] in
  Array.iteri
    (fun r row ->
      String.iteri (fun c x -> if x = ch then acc := ((r * w) + c) :: !acc) row)
    g;
  !acc

let free g p =
  let w = String.length g.(0) in
  g.(p / w).[p mod w] <> '#'

let distances g =
  let w = String.length g.(0) in
  let dist = Array.make (Array.length g * w) max_int and todo = Queue.create () in
  let steps = [| -w; w; -1; 1 |] in
  let reach p d =
    if free g p && dist.(p) = max_int then begin
      dist.(p) <- d;
      Queue.add p todo
    end
  in
  List.iter (fun p -> reach p 0) (find 'S' g);
  while not (Queue.is_empty todo) do
    let p = Queue.pop todo in
    Array.iter (fun o -> reach (p + o) (dist.(p) + 1)) steps
  done;
  dist

let astar g start =
  let w = String.length g.(0) in
  let dist = distances g in
  let steps = [| -w; w; -1; 1 |] in
  let move o p = if free g (p + o) then p + o else p in
  let far s = Array.fold_left (fun m p -> max m dist.(p)) 0 s in
  let pack s =
    let b = Bytes.create (2 * Array.length s) in
    Array.iteri (fun i p -> Bytes.set_uint16_le b (2 * i) p) s;
    Bytes.unsafe_to_string b
  in
  let best = Hashtbl.create 4096 in
  let todo = Array.init 4096 (fun _ -> Stack.create ()) in
  let visit s n =
    let k = pack s in
    match Hashtbl.find_opt best k with
    | Some m when m <= n -> ()
    | _ ->
        Hashtbl.replace best k n;
        Stack.push (k, s, n) todo.(n + far s)
  in
  visit start 0;
  let rec search f =
    match Stack.pop_opt todo.(f) with
    | None -> search (f + 1)
    | Some (k, s, n) ->
        if far s = 0 then n
        else begin
          if Hashtbl.find best k = n then
            Array.iter (fun o -> visit (Array.map (move o) s) (n + 1)) steps;
          search f
        end
  in
  search 0

let solve lines broadcast =
  List.fold_left
    (fun acc g ->
      let rs = Array.of_list (find '@' g) in
      let moves =
        if broadcast then astar g rs
        else Array.fold_left (fun n p -> n + astar g [| p |]) 0 rs
      in
      acc * moves)
    1 (regions lines)

let part1 lines = solve lines false
let part2 lines = solve lines true

let () =
  let lines = read_input "input.txt" in
  Printf.printf "Part 1: %d\n" (part1 lines);
  Printf.printf "Part 2: %d\n" (part2 lines)
