let read_input filename =
  In_channel.with_open_text filename In_channel.input_lines

let parse line =
  match String.split_on_char ' ' line with
  | [ n; "is"; "at"; c ] ->
      Scanf.sscanf c "%d,%d" (fun x y -> ([ (n, 1.) ], x, y))
  | [ n; "is"; "between"; a; "and"; b ] ->
      ([ (n, 2.); (a, -1.); (b, -1.) ], 0, 0)
  | [ n; "is"; c; "from"; a ] ->
      Scanf.sscanf c "%d,%d" (fun dx dy -> ([ (n, 1.); (a, -1.) ], dx, dy))
  | _ -> assert false

let solve eqs target =
  let ids = Hashtbl.create 1000 in
  let id n =
    if not (Hashtbl.mem ids n) then Hashtbl.add ids n (Hashtbl.length ids);
    Hashtbl.find ids n
  in
  List.iter (fun (ts, _, _) -> List.iter (fun (n, _) -> ignore (id n)) ts) eqs;
  let nv = Hashtbl.length ids in
  let m =
    eqs
    |> List.map (fun (ts, x, y) ->
        let r = Array.make (nv + 2) 0. in
        List.iter (fun (n, k) -> r.(id n) <- r.(id n) +. k) ts;
        r.(nv) <- float_of_int x;
        r.(nv + 1) <- float_of_int y;
        r)
    |> Array.of_list
  in
  let rows = Array.length m and r = ref 0 in
  for c = 0 to nv - 1 do
    if !r < rows then begin
      let p = ref !r in
      for i = !r to rows - 1 do
        if abs_float m.(i).(c) > abs_float m.(!p).(c) then p := i
      done;
      if abs_float m.(!p).(c) > 1e-9 then begin
        let t = m.(!p) in
        m.(!p) <- m.(!r);
        m.(!r) <- t;
        let pv = t.(c) in
        for j = c to nv + 1 do
          t.(j) <- t.(j) /. pv
        done;
        Array.iteri
          (fun i row ->
            let f = row.(c) in
            if i <> !r && f <> 0. then
              for j = c to nv + 1 do
                row.(j) <- row.(j) -. (f *. t.(j))
              done)
          m;
        incr r
      end
    end
  done;
  let c = id target in
  let known row =
    abs_float (row.(c) -. 1.) < 1e-6
    && List.for_all
         (fun j -> j = c || abs_float row.(j) < 1e-6)
         (List.init nv Fun.id)
  in
  let row = Option.get (Array.find_opt known m) in
  (int_of_float (Float.round row.(nv)), int_of_float (Float.round row.(nv + 1)))

let part1 defs = solve defs "SHOVEL"
let part2 defs = solve defs "X"

let () =
  let defs =
    read_input "input.txt" |> List.map String.trim
    |> List.filter (( <> ) "")
    |> List.map parse
  in
  let x, y = part1 defs in
  Printf.printf "Part 1: %d,%d\n" x y;
  let x, y = part2 defs in
  Printf.printf "Part 2: %d,%d\n" x y

(* let read_input filename =
  In_channel.with_open_text filename In_channel.input_lines

type def =
  | At of int * int
  | From of int * int * string
  | Between of string * string

let parse line =
  match String.split_on_char ' ' line with
  | [ n; "is"; "at"; c ] ->
      Scanf.sscanf c "%d,%d" (fun x y -> (n, At (x, y)))
  | [ n; "is"; "between"; a; "and"; b ] -> (n, Between (a, b))
  | [ n; "is"; c; "from"; a ] ->
      Scanf.sscanf c "%d,%d" (fun dx dy -> (n, From (dx, dy, a)))
  | _ -> assert false

let resolve pos = function
  | At (x, y) -> Some (x, y)
  | From (dx, dy, a) ->
      Option.map (fun (x, y) -> (x + dx, y + dy)) (Hashtbl.find_opt pos a)
  | Between (a, b) -> (
      match Hashtbl.find_opt pos a, Hashtbl.find_opt pos b with
      | Some (x1, y1), Some (x2, y2) -> Some ((x1 + x2) / 2, (y1 + y2) / 2)
      | _ -> None)

let solve defs target =
  let pos = Hashtbl.create 1000 in
  let rec fix () =
    let changed = ref false in
    List.iter
      (fun (n, d) ->
        if not (Hashtbl.mem pos n) then
          Option.iter
            (fun p ->
              Hashtbl.replace pos n p;
              changed := true)
            (resolve pos d))
      defs;
    if !changed && not (Hashtbl.mem pos target) then fix ()
  in
  fix ();
  Hashtbl.find pos target

let part1 defs = solve defs "SHOVEL"

let () =
  let defs =
    read_input "input.txt"
    |> List.map String.trim
    |> List.filter (( <> ) "")
    |> List.map parse
  in
  let x, y = part1 defs in
  Printf.printf "Part 1: %d,%d\n" x y *)
