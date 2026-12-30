import Config

port_free? = fn port ->
  case :gen_tcp.listen(port, ip: {127, 0, 0, 1}, reuseaddr: true) do
    {:ok, socket} -> :gen_tcp.close(socket) == :ok
    {:error, _reason} -> false
  end
end

port =
  case System.get_env("PORT") do
    nil -> Enum.find(4000..4099, 4000, port_free?)
    port -> String.to_integer(port)
  end

config :orlog, OrlogWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: port],
  check_origin: false,
  code_reloader: true,
  debug_errors: true,
  watchers: [
    esbuild: {Esbuild, :install_and_run, [:orlog, ~w(--sourcemap=inline --watch)]}
  ],
  live_reload: [
    web_console_logger: true,
    patterns: [
      ~r"priv/static/(?!uploads/).*\.(js|css|png|jpeg|jpg|gif|svg)$",
      ~r"lib/orlog_web/.*(ex|heex)$"
    ]
  ]

config :phoenix, :stacktrace_depth, 20
config :phoenix, :plug_init_mode, :runtime
