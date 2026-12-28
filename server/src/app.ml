let () =
  Dream.run
  @@ Dream.logger
  @@ Dream.router [
    Cs2_controller.status;
    Cs2_controller.item_data;
    Cs2_controller.item_history;
    Cs2_controller.item_prediction;
  ]
