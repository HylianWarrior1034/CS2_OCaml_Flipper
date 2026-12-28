(* Core hides the standard Unix module. *)
module Clock = Unix
open Core

let days = 30

let items =
  [ ("SG 553 | Lush Ruins (Factory New)", "rifle", "sg 553", 0.49);
    ("AK-47 | Redline (Field-Tested)", "rifle", "ak-47", 34.5);
    ("AWP | Asiimov (Field-Tested)", "sniper rifle", "awp", 158.);
    ("M4A4 | Howl (Factory New)", "rifle", "m4a4", 5400.);
    ("Glock-18 | Fade (Factory New)", "pistol", "glock-18", 1750.);
    ("MP5-SD | Nitro (Factory New)", "smg", "mp5-sd", 1.2) ]

let wears = [ "Factory New"; "Minimal Wear"; "Field-Tested"; "Well-Worn"; "Battle-Scarred" ]

(* Any name shaped like "Weapon | Skin (Wear)" exists. Names not listed above are given a
   price based on the name. *)
let find_item (name : string) : (string * string * float) option =
  match List.find items ~f:(fun (known, _, _, _) -> String.equal known name) with
  | Some (_, group, item_type, price) -> Some (group, item_type, price)
  | None ->
    let has_wear = List.exists wears ~f:(fun w -> String.is_suffix name ~suffix:(" (" ^ w ^ ")")) in
    (match String.substr_index name ~pattern:" | " with
     | Some pos when pos > 0 && has_wear ->
       let random = Random.State.make [| String.hash name |] in
       let price = Float.exp (Random.State.float_range random (-1.) 5.) in
       Some ("weapon", String.lowercase (String.prefix name pos), price)
     | _ -> None)

let round_cents (price : float) : float =
  Float.max 0.03 (Float.round_nearest (price *. 100.) /. 100.)

(* Oldest first. The same name always gives the same prices. *)
let prices (name : string) (base : float) : float list =
  let random = Random.State.make [| String.hash name; 1 |] in
  let _, prices =
    List.fold_map (List.init days ~f:Fn.id) ~init:base ~f:(fun price _ ->
      let pull = 0.15 *. (base -. price) /. base in
      let change = pull +. Random.State.float_range random (-0.06) 0.06 in
      let price = price *. (1. +. change) in
      (price, round_cents price))
  in
  prices

let date_string (days_ago : int) : string =
  let tm = Clock.gmtime (Clock.time () -. (86400. *. Float.of_int days_ago)) in
  sprintf "%04d-%02d-%02dT00:00:00+00:00" (tm.tm_year + 1900) (tm.tm_mon + 1) tm.tm_mday

let item_id (name : string) : string = sprintf "mock-%08x" (String.hash name)

let item (name : string) : Yojson.Basic.t option =
  Option.map (find_item name) ~f:(fun (group, item_type, base) ->
    `Assoc
      [ ("id", `String (item_id name));
        ("markethashname", `String name);
        ("itemgroup", `String group);
        ("itemtype", `String item_type);
        ("pricemin", `Float (List.last_exn (prices name base))) ])

let history (name : string) : Yojson.Basic.t list option =
  Option.map (find_item name) ~f:(fun (_, _, base) ->
    List.rev (prices name base)
    |> List.mapi ~f:(fun days_ago price ->
        `Assoc
          [ ("id", `Int (days - days_ago));
            ("avg", `Float price);
            ("sold", `Int (1 + (String.hash (name ^ Int.to_string days_ago) % 40)));
            ("createdat", `String (date_string days_ago));
            ("itemid", `String (item_id name)) ]))
