let read_input filename =
  In_channel.with_open_text filename In_channel.input_lines

let step =
  [|
    (-1, 0);
    (1, 0);
    (0, -1);
    (0, 1)
  |]

let shapes =
  [
    ('|', 3, 2);
    ('-', 12, 3);
    ('F', 10, 5);
    ('7', 6, 7);
    ('L', 9, 11);
    ('J', 5, 13);
  ]

let mask ch =
  let _, m, _ =
    List.find
      (fun (t, _, _) -> t = ch)
      shapes
  in
  m

let cost m =
  List.fold_left
    (fun acc (_, k, t) ->
      if k = m then t else acc)
    0
    shapes

let solve lines single_loop =
  let g = Array.of_list lines in
  let h = Array.length g and w = String.length g.(0) in
  let tile r c = r >= 0 && r < h && c >= 0 && c < w && g.(r).[c] <> '#' in
  let nb r c d =
    let dr, dc = step.(d) in
    (r + dr, c + dc)
  in
  let each f =
    for r = 0 to h - 1 do
      for c = 0 to w - 1 do
        if tile r c then f r c
      done
    done
  in
  let e = Array.init h (fun _ -> Array.init w (fun _ -> Array.make 4 0)) in
  let todo = Stack.create () in
  let set r c d v =
    let r2, c2 = nb r c d in
    e.(r).(c).(d) <- v;
    Stack.push (r, c) todo;
    if tile r2 c2 then begin
      e.(r2).(c2).(d lxor 1) <- v;
      Stack.push (r2, c2) todo
    end
  in
  each (fun r c ->
      Stack.push (r, c) todo;
      for d = 0 to 3 do
        let r2, c2 = nb r c d in
        if not (tile r2 c2) then e.(r).(c).(d) <- 2
        else if g.(r).[c] <> '.' then
          set r c d (if mask g.(r).[c] land (1 lsl d) <> 0 then 1 else 2)
      done);
  let settle () =
    while not (Stack.is_empty todo) do
      let r, c = Stack.pop todo in
      let count v =
        Array.fold_left (fun n x -> if x = v then n + 1 else n) 0 e.(r).(c)
      in
      let fill v =
        Array.iteri (fun d x -> if x = 0 then set r c d v) e.(r).(c)
      in
      if count 1 = 2 then fill 2 else if count 1 + count 0 <= 2 then fill 1
    done
  in
  let early_loops () =
    let seg = Array.make_matrix h w (-1) and n = ref 0 in
    let rec flood r c =
      seg.(r).(c) <- !n;
      Array.iteri
        (fun d x ->
          let r2, c2 = nb r c d in
          if x = 1 && seg.(r2).(c2) < 0 then flood r2 c2)
        e.(r).(c)
    in
    each (fun r c ->
        if seg.(r).(c) < 0 then begin
          flood r c;
          incr n
        end);
    let found = ref false in
    if !n > 1 then
      each (fun r c ->
          Array.iteri
            (fun d x ->
              let r2, c2 = nb r c d in
              if x = 0 && seg.(r).(c) = seg.(r2).(c2) then begin
                set r c d 2;
                found := true
              end)
            e.(r).(c));
    !found
  in
  settle ();
  while single_loop && early_loops () do
    settle ()
  done;
  let total = ref 0 in
  each (fun r c ->
      let m = ref 0 in
      Array.iteri (fun d x -> if x = 1 then m := !m lor (1 lsl d)) e.(r).(c);
      total := !total + (cost !m * (1 + r + (1000 * c))));
  !total

let part1 lines = solve lines false
let part2 lines = solve lines true

let () =
  let lines =
    read_input "input.txt" |> List.map String.trim |> List.filter (( <> ) "")
  in
  Printf.printf "Part 1: %d\n" (part1 lines);
  Printf.printf "Part 2: %d\n" (part2 lines)

(* let read_input filename =
  In_channel.with_open_text filename In_channel.input_lines

let mask = function
  | '|' -> 3
  | '-' -> 12
  | 'F' -> 10
  | '7' -> 6
  | 'L' -> 9
  | 'J' -> 5
  | _ -> 0

let cost = function
  | 3 -> 2
  | 12 -> 3
  | 10 -> 5
  | 6 -> 7
  | 9 -> 11
  | 5 -> 13
  | _ -> 0

let dirs = [ (1, 2, -1, 0); (2, 1, 1, 0); (4, 8, 0, -1); (8, 4, 0, 1) ]

let setup lines =
  let rows = Array.of_list lines in
  let cand =
    Array.map
      (fun row ->
        Array.init (String.length row) (fun c ->
            match row.[c] with
            | '.' -> [ 3; 12; 10; 6; 9; 5 ]
            | ch -> [ mask ch ]))
      rows
  in
  (rows, cand)

let prop rows cand =
  let h = Array.length rows and w = String.length rows.(0) in
  let around r c =
    if r < 0 || r >= h || c < 0 || c >= w then [ 0 ] else cand.(r).(c)
  in
  let fits r c s =
    List.for_all
      (fun (d, o, dr, dc) ->
        List.exists
          (fun t -> (t land o <> 0) = (s land d <> 0))
          (around (r + dr) (c + dc)))
      dirs
  in
  let ok = ref true and changed = ref true in
  while !ok && !changed do
    changed := false;
    for r = 0 to h - 1 do
      for c = 0 to w - 1 do
        if rows.(r).[c] = '.' then begin
          let next = List.filter (fits r c) cand.(r).(c) in
          if next = [] then ok := false
          else if List.length next <> List.length cand.(r).(c) then begin
            cand.(r).(c) <- next;
            changed := true
          end
        end
      done
    done
  done;
  !ok

let score cand =
  let total = ref 0 in
  Array.iteri
    (fun r row ->
      Array.iteri
        (fun c l ->
          match l with
          | [ s ] -> total := !total + (cost s * (1 + r + (1000 * c)))
          | _ -> ())
        row)
    cand;
  !total

let loops_ok rows cand =
  let h = Array.length rows and w = String.length rows.(0) in
  let total = ref 0 in
  Array.iter (String.iter (fun ch -> if ch <> '#' then incr total)) rows;
  let seen = Array.make_matrix h w false in
  let ok = ref true in
  for r0 = 0 to h - 1 do
    for c0 = 0 to w - 1 do
      if !ok && not seen.(r0).(c0) then
        match cand.(r0).(c0) with
        | [ m ] when m <> 0 ->
            let r = ref r0 and c = ref c0 in
            let d = ref (m land -m) and n = ref 0 and go = ref true in
            while !go do
              seen.(!r).(!c) <- true;
              incr n;
              let _, o, dr, dc = List.find (fun (b, _, _, _) -> b = !d) dirs in
              r := !r + dr;
              c := !c + dc;
              if !r < 0 || !r >= h || !c < 0 || !c >= w then go := false
              else
                match cand.(!r).(!c) with
                | [ nm ] when nm land o <> 0 ->
                    if !r = r0 && !c = c0 then begin
                      if !n <> !total then ok := false;
                      go := false
                    end
                    else d := nm lxor o
                | _ -> go := false
            done
        | _ -> ()
    done
  done;
  !ok

let part1 lines =
  let rows, cand = setup lines in
  ignore (prop rows cand);
  score cand

let rec search rows cand =
  if not (prop rows cand && loops_ok rows cand) then None
  else begin
    let best = ref None in
    Array.iteri
      (fun r row ->
        Array.iteri
          (fun c l ->
            let k = List.length l in
            match !best with
            | Some (bk, _, _) when bk <= k -> ()
            | _ -> if k > 1 then best := Some (k, r, c))
          row)
      cand;
    match !best with
    | None -> Some cand
    | Some (_, r, c) ->
        List.find_map
          (fun s ->
            let next = Array.map Array.copy cand in
            next.(r).(c) <- [ s ];
            search rows next)
          cand.(r).(c)
  end

let part2 lines =
  let rows, cand = setup lines in
  score (Option.get (search rows cand))

let () =
  let lines =
    read_input "input.txt"
    |> List.map String.trim
    |> List.filter (( <> ) "")
  in
  Printf.printf "Part 1: %d\n" (part1 lines);
  Printf.printf "Part 2: %d\n" (part2 lines) *)
