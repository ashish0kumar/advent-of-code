let read_input filename =
  In_channel.with_open_text filename In_channel.input_lines

let parse lines =
  let adj = Hashtbl.create 1000 in
  let add a b =
    let cur = Option.value (Hashtbl.find_opt adj a) ~default:[] in
    Hashtbl.replace adj a (b :: cur)
  in
  List.iter
    (fun line ->
      match String.split_on_char '-' line with
      | [ a; rest ] ->
          let a = int_of_string a in
          String.split_on_char ',' rest
          |> List.iter (fun b ->
                 let b = int_of_string b in
                 add a b;
                 add b a)
      | _ -> ())
    lines;
  adj

let bfs adj start =
  let dist = Hashtbl.create 1000 in
  let queue = Queue.create () in
  Hashtbl.replace dist start 0;
  Queue.add start queue;
  while not (Queue.is_empty queue) do
    let v = Queue.pop queue in
    let d = Hashtbl.find dist v in
    List.iter
      (fun w ->
        if not (Hashtbl.mem dist w) then begin
          Hashtbl.replace dist w (d + 1);
          Queue.add w queue
        end)
      (Hashtbl.find adj v)
  done;
  dist

let part1 adj =
  let n = int_of_float (sqrt (float_of_int (Hashtbl.length adj)) +. 0.5) in
  let corners =
    Hashtbl.fold
      (fun v ns acc ->
        if List.length (List.sort_uniq compare ns) = 2 then v :: acc else acc)
      adj []
  in
  let da = bfs adj (List.hd corners) in
  let b = List.find (fun c -> Hashtbl.find da c = n - 1) corners in
  let db = bfs adj b in
  Hashtbl.fold
    (fun v d acc -> if d = n - 1 && Hashtbl.find db v = n - 1 then v else acc)
    da (-1)

let part2 adj =
  let mem = Hashtbl.create 8 in
  let dist a =
    match Hashtbl.find_opt mem a with
    | Some d -> d
    | None ->
        let d = bfs adj a in
        Hashtbl.replace mem a d;
        d
  in
  let anchors = [ (1, (47, 30)); (2, (29, 59)); (3, (56, 35)) ] in
  let s = 47 / Hashtbl.find (dist 1) 2 in
  let cands anchors id =
    let r = s * Hashtbl.find (dist 1) id in
    let found = ref [] in
    for x = 47 - r to 47 + r do
      for y = 30 - r to 30 + r do
        if List.for_all
             (fun (a, (tx, ty)) ->
               abs (x - tx) + abs (y - ty) = s * Hashtbl.find (dist a) id)
             anchors
        then found := (x, y) :: !found
      done
    done;
    !found
  in
  Hashtbl.to_seq_keys adj
  |> Seq.find_map (fun v ->
         match cands anchors v with
         | [ p ] -> (
             match cands (anchors @ [ (v, p) ]) 2026 with
             | [ q ] -> Some q
             | _ -> None)
         | _ -> None)
  |> Option.get

let () =
  let lines =
    read_input "input.txt"
    |> List.map String.trim
    |> List.filter (( <> ) "")
  in
  let adj = parse lines in
  Printf.printf "Part 1: %d\n" (part1 adj);
  let x, y = part2 adj in
  Printf.printf "Part 2: %d,%d\n" x y
