defmodule BotJVS do
  use Application

  def start(_type, _args) do
    children = [
      BotJVS.Store,
      BotJVS.Consumer
    ]

    opts = [strategy: :one_for_one, name: BotJVS.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
