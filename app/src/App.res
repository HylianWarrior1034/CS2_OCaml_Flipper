type connection = Connecting | Failed(string) | Connected(Api.status)

@react.component
let make = () => {
  let url = RescriptReactRouter.useUrl()
  let (connection, setConnection) = React.useState(_ => Connecting)
  let (apiKey, setApiKey) = React.useState(_ => "")
  // Kept here so that the list survives a visit to the other page.
  let (watched, setWatched) = React.useState((_): array<Watch.t> => [])

  let connect = async () => {
    setConnection(_ => Connecting)
    let status = await Api.getStatus()
    setConnection(_ =>
      switch status {
      | Ok(status) => Connected(status)
      | Error(message) => Failed(message)
      }
    )
  }

  React.useEffect0(() => {
    connect()->ignore
    None
  })

  <div className="bg-gray-300 min-h-screen">
    <Header
      mock={switch connection {
      | Connected({mock}) => mock
      | _ => false
      }}
    />
    {switch connection {
    | Connecting => <p className="p-10 text-center"> {React.string("Connecting...")} </p>
    | Failed(message) =>
      <div role="alert" className="p-10 text-center">
        <p className="mb-4"> {React.string(message)} </p>
        <button
          className="bg-blue-600 text-white font-bold py-2 px-4 rounded"
          onClick={_ => connect()->ignore}>
          {React.string("Try again")}
        </button>
      </div>
    | Connected({mock}) =>
      switch url.path {
      | list{"watcher"} => <Watcher mock apiKey setApiKey items=watched setItems=setWatched />
      | _ => <Trends mock apiKey setApiKey />
      }
    }}
  </div>
}
