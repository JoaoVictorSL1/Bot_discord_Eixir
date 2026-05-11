defmodule BotJVS.Commands do
  alias Nostrum.Api.Message
  alias Nostrum.Struct.Embed

  def ping(msg), do: Message.create(msg.channel_id, "🏓 **Pong!**")

  def ajuda(msg) do
    embed = %Embed{
      title: "🤖 BotJVS - Menu de Comandos",
      description: "Aqui estão as funcionalidades disponíveis no seu bot",
      color: 0x5865F2,
      fields: [
        %{
          name: "🌐 APIs REST",
          value: """
          `!piada` - Piada em PT-BR
          `!conselho` - Conselho de vida
          `!cep <cep>` - Busca endereço
          `!converter <v> <de> <para>` - Moedas
          `!github <user>` - Info do GitHub
          `!traduzir <p> <t>` - Tradução (ex: pt-en)
          `!perfil <nome>` - Perfil Inteligente
          """,
          inline: false
        },
        %{
          name: "💾 Persistência & Utils",
          value: """
          `!lembrar <texto>` - Salva nota no JSON
          `!lembretes` - Lista suas notas
          `!calc <n1> <op> <n2>` - Calculadora
          `!sorteio <min> <max>` - Sorteador
          """,
          inline: false
        }
      ],
      footer: %{text: "BotJVS | Desenvolvido em Elixir"}
    }

    Message.create(msg.channel_id, embeds: [embed])
  end

  def piada(msg) do
    case get_api("https://v2.jokeapi.dev/joke/Any?lang=pt") do
      %{"joke" => j} -> Message.create(msg.channel_id, "🤣 **Piada:**\n#{j}")
      %{"setup" => s, "delivery" => d} -> Message.create(msg.channel_id, "🤣 **#{s}**\n\n*#{d}*")
      _ -> Message.create(msg.channel_id, "❌ Erro ao buscar piada.")
    end
  end

  def converter(msg) do
    "!converter " <> resto = msg.content

    case String.split(resto, " ", trim: true) do
      [valor_s, de_input, para_input] ->
        {valor, _} = Float.parse(valor_s)

        mapa = %{
          "real" => "BRL",
          "reais" => "BRL",
          "brl" => "BRL",
          "dolar" => "USD",
          "dollar" => "USD",
          "usd" => "USD",
          "euro" => "EUR",
          "eur" => "EUR",
          "libra" => "GBP",
          "gbp" => "GBP",
          "peso" => "ARS",
          "ars" => "ARS",
          "iene" => "JPY",
          "jpy" => "JPY"
        }

        de = Map.get(mapa, String.downcase(de_input), String.upcase(de_input))
        para = Map.get(mapa, String.downcase(para_input), String.upcase(para_input))

        case get_api("https://open.er-api.com/v6/latest/#{de}") do
          %{"rates" => rates} when is_map(rates) ->
            taxa = Map.get(rates, para)

            if taxa do
              resultado = Float.round(valor * taxa, 2)

              embed = %Embed{
                title: "💱 Conversão de Moedas",
                color: 0x2ECC71,
                fields: [
                  %{name: "Entrada", value: "#{valor} #{de}", inline: true},
                  %{name: "Saída", value: "**#{resultado} #{para}**", inline: true}
                ],
                footer: %{text: "Fonte: ExchangeRate-API"}
              }

              Message.create(msg.channel_id, embeds: [embed])
            else
              Message.create(msg.channel_id, "❌ Não encontrei a taxa para `#{para}`.")
            end

          _ ->
            Message.create(msg.channel_id, "❌ Erro na cotação.")
        end

      _ ->
        Message.create(msg.channel_id, "❌ Use: `!converter 100 real dolar`")
    end
  end

  def cep(msg) do
    "!cep " <> val_raw = msg.content
    val = String.trim(val_raw)

    case get_api("https://viacep.com.br/ws/#{val}/json/") do
      %{"logradouro" => l, "localidade" => c, "uf" => uf} ->
        embed = %Embed{
          title: "📍 Endereço Localizado",
          color: 0xE74C3C,
          fields: [
            %{name: "Rua", value: l, inline: false},
            %{name: "Cidade/UF", value: "#{c}-#{uf}", inline: true},
            %{name: "CEP", value: val, inline: true}
          ]
        }

        Message.create(msg.channel_id, embeds: [embed])

      _ ->
        Message.create(msg.channel_id, "❌ CEP não encontrado.")
    end
  end

  def github(msg) do
    "!github " <> user = msg.content
    u = String.trim(user)

    case get_api("https://api.github.com/users/#{URI.encode(u)}") do
      %{"login" => login} = dados ->
        name = Map.get(dados, "name", login)
        bio = Map.get(dados, "bio", "Sem bio disponível.")
        repos = Map.get(dados, "public_repos", 0)
        followers = Map.get(dados, "followers", 0)

        embed = %Embed{
          title: "🐙 GitHub: #{name}",
          color: 0x24292E,
          thumbnail: %{url: Map.get(dados, "avatar_url")},
          description: bio,
          fields: [
            %{name: "Repositórios", value: "#{repos}", inline: true},
            %{name: "Seguidores", value: "#{followers}", inline: true},
            %{name: "Perfil", value: "[Clique Aqui](https://github.com/#{login})", inline: false}
          ]
        }

        Message.create(msg.channel_id, embeds: [embed])

      _ ->
        Message.create(msg.channel_id, "❌ Usuário não encontrado.")
    end
  end

  def perfil(msg) do
    "!perfil " <> nome = msg.content
    n = String.trim(nome)
    t1 = Task.async(fn -> get_api("https://api.agify.io?#{URI.encode_query(%{"name" => n})}") end)
    t2 = Task.async(fn -> get_api("https://api.nationalize.io?#{URI.encode_query(%{"name" => n})}") end)
    age = Task.await(t1)["age"]
    c_list = Task.await(t2)["country"] || []
    country = if length(c_list) > 0, do: List.first(c_list)["country_id"], else: "??"
    BotJVS.Store.add_historico_perfil(msg.author.id, "#{n} (Idade: #{age}, País: #{country})")

    embed = %Embed{
      title: "👤 Perfil Inteligente: #{n}",
      color: 0x9B59B6,
      fields: [
        %{name: "Idade Estimada", value: "#{age || "Desconhecida"} anos", inline: true},
        %{name: "Nacionalidade", value: country, inline: true}
      ],
      footer: %{text: "Histórico salvo localmente"}
    }

    Message.create(msg.channel_id, embeds: [embed])
  end

  def traduzir(msg) do
    "!traduzir " <> resto = msg.content

    case String.split(resto, " ", parts: 2) do
      [par, txt] ->
        lp = String.replace(par, "-", "|")

        query = URI.encode_query(%{"q" => txt, "langpair" => lp})
        res = get_api("https://api.mymemory.translated.net/get?#{query}")

        case res do
          %{"responseData" => %{"translatedText" => trad}} ->
            embed = %Embed{
              title: "🌐 Tradução Realizada",
              color: 0x3498DB,
              description: "**Original:** #{txt}\n**Traduzido:** #{trad}",
              footer: %{text: "Par: #{par}"}
            }

            Message.create(msg.channel_id, embeds: [embed])

          _ ->
            Message.create(msg.channel_id, "❌ Erro na tradução.")
        end

      _ ->
        Message.create(msg.channel_id, "❌ Use: `!traduzir pt-en Olá`")
    end
  end

  def conselho(msg) do
    case get_api("https://api.adviceslip.com/advice") do
      %{"slip" => %{"advice" => c_en}} ->
        query = URI.encode_query(%{"q" => c_en, "langpair" => "en|pt"})
        url_t = "https://api.mymemory.translated.net/get?#{query}"

        c_pt =
          case get_api(url_t) do
            %{"responseData" => %{"translatedText" => t}} -> t
            _ -> c_en
          end

        embed = %Embed{title: "💡 Conselho do Dia", description: c_pt, color: 0x1ABC9C}
        Message.create(msg.channel_id, embeds: [embed])

      _ ->
        Message.create(msg.channel_id, "❌ Erro.")
    end
  end

  def lembrar(msg) do
    "!lembrar " <> t = msg.content
    BotJVS.Store.add_lembrete(msg.author.id, String.trim(t))
    Message.create(msg.channel_id, "✅ **Lembrete salvo!**")
  end

  def lembretes(msg) do
    l = BotJVS.Store.get_lembretes(msg.author.id)
    content = if Enum.empty?(l), do: "Vazio.", else: Enum.map(l, &"• #{&1}") |> Enum.join("\n")
    embed = %Embed{title: "📋 Seus Lembretes", description: content, color: 0x34495E}
    Message.create(msg.channel_id, embeds: [embed])
  end

  def calc(msg) do
    "!calc " <> expressao = msg.content
    limpa = String.trim(expressao)

    if Regex.match?(~r/^[0-9\+\-\*\/\(\)\. ]+$/, limpa) do
      try do
        {resultado, _} = Code.eval_string(limpa)
        Message.create(msg.channel_id, "🔢 **Cálculo:** `#{limpa}` = **#{resultado}**")
      rescue
        _ -> Message.create(msg.channel_id, "❌ Erro.")
      end
    else
      Message.create(msg.channel_id, "❌ Use apenas números e operadores.")
    end
  end

  def sorteio(msg) do
    "!sorteio " <> resto = msg.content

    case String.split(resto, " ", trim: true) do
      [min_s, max_s] ->
        {min, _} = Integer.parse(min_s)
        {max, _} = Integer.parse(max_s)
        Message.create(msg.channel_id, "🎲 Sorteado: **#{Enum.random(min..max)}**")

      _ ->
        Message.create(msg.channel_id, "❌ Use: `!sorteio 1 10`")
    end
  end

  defp get_api(url) do
    headers = [{"User-Agent", "Mozilla/5.0 (BotJVS)"}, {"Accept", "application/json"}]

    case Tesla.get(url, headers: headers) do
      {:ok, %Tesla.Env{status: 200, body: b}} ->
        case Jason.decode(b) do
          {:ok, decoded} -> decoded
          _ -> %{}
        end

      _ ->
        %{}
    end
  rescue
    _ -> %{}
  end
end
