module NavLink = {
  @react.component
  let make = (~path: string, ~children) =>
    <a
      href=path
      className="text-white hover:underline"
      onClick={event =>
        if !(ReactEvent.Mouse.metaKey(event) || ReactEvent.Mouse.ctrlKey(event)) {
          ReactEvent.Mouse.preventDefault(event)
          RescriptReactRouter.push(path)
        }}>
      children
    </a>
}

@react.component
let make = (~mock: bool) => {
  <nav className="flex items-center flex-wrap gap-6 bg-teal-700 p-6 text-white">
    <div className="flex items-center">
      <svg
        className="fill-current h-8 w-8 mr-2"
        width="54"
        height="54"
        viewBox="0 0 54 54"
        xmlns="http://www.w3.org/2000/svg">
        <path
          d="M13.5 22.1c1.8-7.2 6.3-10.8 13.5-10.8 10.8 0 12.15 8.1 17.55 9.45 3.6.9 6.75-.45 9.45-4.05-1.8 7.2-6.3 10.8-13.5 10.8-10.8 0-12.15-8.1-17.55-9.45-3.6-.9-6.75.45-9.45 4.05zM0 38.3c1.8-7.2 6.3-10.8 13.5-10.8 10.8 0 12.15 8.1 17.55 9.45 3.6.9 6.75-.45 9.45-4.05-1.8 7.2-6.3 10.8-13.5 10.8-10.8 0-12.15-8.1-17.55-9.45-3.6-.9-6.75.45-9.45 4.05z"
        />
      </svg>
      <span className="font-semibold text-xl tracking-tight">
        {React.string("OCaml Price Predictor")}
      </span>
    </div>
    <NavLink path="/trends"> {React.string("Trends")} </NavLink>
    <NavLink path="/watcher"> {React.string("Watcher")} </NavLink>
    {mock
      ? <span className="ml-auto text-sm border border-white rounded px-2 py-1">
          {React.string("Mock data")}
        </span>
      : React.null}
  </nav>
}
