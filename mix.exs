defmodule BotJVS.MixProject do
  use Mix.Project

  def project do
    [
      app: :bot_jvs,
      version: "0.1.0",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  def application do
    [
      extra_applications: [:logger],
      mod: {BotJVS, []}
    ]
  end

  defp deps do
    [
      {:nostrum, "~> 0.8"},
      {:tesla, "~> 1.12"},
      {:hackney, "~> 1.20"},
      {:jason, "~> 1.4"}
    ]
  end
end
