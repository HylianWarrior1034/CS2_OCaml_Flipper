type prediction =
  | NoPrediction
  | Unavailable(string)
  | Chance(float)

let defaultItem = "SG 553 | Lush Ruins (Factory New)"

@react.component
let make = (~mock: bool, ~apiKey: string, ~setApiKey) => {
  let (hashName, setHashName) = React.useState(_ => defaultItem)
  let (shownItem, setShownItem) = React.useState(_ => "")
  let (graphData, setGraphData) = React.useState((_): array<Api.pricePoint> => [])
  let (prediction, setPrediction) = React.useState(_ => NoPrediction)
  let (error, setError) = React.useState(_ => None)
  let (loading, setLoading) = React.useState(_ => false)
  let (submitted, setSubmitted) = React.useState(_ => false)

  let itemHash = hashName->String.trim
  let missingApiKey = !mock && apiKey == ""

  let load = async () => {
    setSubmitted(_ => true)
    if itemHash != "" && !missingApiKey {
      setLoading(_ => true)
      setError(_ => None)
      switch await Api.getHistory(~apiKey, ~itemHash) {
      | Error(message) =>
        setGraphData(_ => [])
        setPrediction(_ => NoPrediction)
        setError(_ => Some(message))
      | Ok(history) =>
        let prices = history->Array.map(point => point.price)
        let prediction = if prices->Array.length < Api.daysForPrediction {
          Unavailable("A prediction needs at least ten days of prices.")
        } else {
          switch await Api.getPrediction(prices) {
          | Ok({prediction}) => Chance(prediction)
          | Error(message) => Unavailable(message)
          }
        }
        setShownItem(_ => itemHash)
        setGraphData(_ => history->Array.toReversed)
        setPrediction(_ => prediction)
      }
      setLoading(_ => false)
    }
  }

  // Mock data needs no key, so the page can open with a graph.
  React.useEffect1(() => {
    if mock {
      load()->ignore
    }
    None
  }, [mock])

  <div className="p-6 lg:p-10 flex flex-col lg:flex-row gap-10">
    <div className="flex-1 min-w-0 bg-white rounded-xl shadow-md p-5">
      {switch (graphData, error) {
      | (_, Some(message)) =>
        <p role="alert" className="h-80 flex items-center justify-center text-center text-red-700">
          {React.string(message)}
        </p>
      | ([], None) =>
        <p className="h-80 flex items-center justify-center text-gray-600">
          {React.string(loading ? "Loading prices..." : "Fetch an item to see its price history.")}
        </p>
      | (data, None) =>
        <>
          <h1 className="font-semibold mb-4"> {React.string(shownItem ++ ", daily price")} </h1>
          <LineGraph data />
        </>
      }}
    </div>
    <form
      className="flex flex-col gap-6 lg:w-96"
      onSubmit={event => {
        ReactEvent.Form.preventDefault(event)
        load()->ignore
      }}>
      {mock ? React.null : <ApiKeyField apiKey setApiKey error={submitted && missingApiKey} />}
      <Mui.TextField
        error={submitted && itemHash == ""}
        id="item-name"
        fullWidth=true
        label={React.string("Item name")}
        helperText={React.string("The full market name, with the wear")}
        value={Mui.TextField.Value.string(hashName)}
        onChange={event => {
          let value = ReactEvent.Form.target(event)["value"]
          setHashName(_ => value)
        }}
      />
      <button
        type_="submit"
        disabled=loading
        className="bg-blue-600 hover:bg-blue-700 disabled:opacity-50 text-white font-bold py-2 px-4 rounded">
        {React.string(loading ? "Loading..." : "Fetch History and Prediction")}
      </button>
      <div className="text-center">
        <p className="mb-3"> {React.string("Expected Movement Tomorrow")} </p>
        {switch prediction {
        | NoPrediction => <p className="text-gray-600"> {React.string("No prediction yet")} </p>
        | Unavailable(message) => <p className="text-gray-600"> {React.string(message)} </p>
        | Chance(up) =>
          let goesUp = up >= 0.5
          let percent = Float.toFixed((goesUp ? up : 1. -. up) *. 100.)
          <p className={`font-bold text-lg ${goesUp ? "text-green-800" : "text-red-700"}`}>
            {React.string(`${percent}% CHANCE TO GO ${goesUp ? "UP" : "DOWN"}`)}
          </p>
        }}
      </div>
    </form>
  </div>
}
