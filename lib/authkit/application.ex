defmodule AuthKit.Application do
  use Application

  @impl true
  def start(_type, _args) do
    children = [
      AuthKit.SessionStorage
    ]

    opts = [strategy: :one_for_one, name: AuthKit.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
