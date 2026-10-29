# LivreTV

Player de IPTV gratuito para Roku. O app não vem com canais: você adiciona o endereço de uma lista **M3U** (do seu provedor, ou uma lista pública de canais abertos) e ele separa tudo em **Ao vivo**, **Filmes** e **Séries**.

## O que já funciona

- Abas no topo: **Ao vivo**, **Filmes**, **Séries** e **Configurações**
- Categorias na lateral (a partir do `group-title` da lista), com ícone escolhido pelo nome da categoria
- Ao vivo: grade de canais com logo, favoritos (botão `*`), troca de canal com **Cima/Baixo** no player
- Filmes: grade de pôsteres; o player usa a barra nativa do Roku (avançar, voltar, pausar)
- Séries: episódios agrupados por série (reconhece `S01E02`, `S1 E2`...), com o próximo episódio tocando sozinho
- Configurações: lista atual, quantos canais/filmes/séries ela tem, trocar ou recarregar a lista
- Tenta `.m3u8` automaticamente quando o link é `.ts` (padrão de muitos servidores)
- Respeita `#EXTVLCOPT:http-user-agent` e `http-referrer` da lista
- Configuração pelo celular: a TV mostra um QR Code, você abre a página no navegador e cola o link da lista ou envia o arquivo `.m3u`
- Lista enviada pelo computador, sem precisar digitar no controle

### Como ele separa canais, filmes e séries

1. Links no padrão Xtream (`/live/`, `/movie/`, `/series/`) dizem o tipo direto.
2. Fora isso, só vira filme ou série o que aponta para um arquivo de vídeo (`.mp4`, `.mkv`, `.avi`, `.mov`, `.webm`). Categorias como "Filmes e Séries" com links de transmissão continuam em **Ao vivo**.
3. Arquivos com `S01E02` no nome, ou em categorias com "série"/"temporada", vão para **Séries**. O resto vai para **Filmes**.

## Instalar no seu Roku (modo desenvolvedor)

1. **Ative o modo desenvolvedor** no Roku: com o controle, aperte
   `Home` 3x, `Cima` 2x, `Direita`, `Esquerda`, `Direita`, `Esquerda`, `Direita`.
   Aceite os termos, crie uma senha e anote o **IP** que aparece na tela. O Roku vai reiniciar.
2. **Instale** pelo PowerShell, dentro desta pasta:
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\instalar.ps1 -RokuIP 192.168.0.50 -Senha SUA_SENHA
   ```
3. **Configure a lista pelo celular**: na tela de boas-vindas ou em **Configurações**, aponte a câmera do celular para o QR Code. Abre uma página onde você cola o link da lista e manda para a TV. O celular precisa estar no mesmo Wi-Fi; se preferir, digite no navegador o endereço que aparece embaixo do código (ex.: `192.168.0.50:8888`).

   Se o servidor da lista não entregar para o Roku (alguns só respondem a certos apps), baixe a lista no navegador do celular e use **Enviar arquivo para a TV** na mesma página (até 100 MB). O arquivo fica guardado no cache do Roku; se o sistema limpar o cache, é só enviar de novo.

   Listas Xtream completas costumam ter centenas de milhares de filmes e episódios, mais do que o Roku aguenta na memória. O LivreTV carrega todos os canais ao vivo e os primeiros 20.000 filmes e episódios (`maxVod` em `PlaylistTask.brs`). Quando a lista passa pelo celular, ele já faz esse corte e tira atributos sem uso antes de enviar, e a TV recebe um arquivo bem menor.

   Também dá para mandar a lista pelo computador:
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\enviar-lista.ps1 -RokuIP 192.168.0.50 -Url "http://seu-provedor/lista.m3u"
   ```
   Se der erro, no Roku vá em *Configurações > Sistema > Configurações avançadas do sistema > Controle por apps móveis* e deixe **Permissivo**.

O app fica instalado mesmo depois de desligar o Roku, com o nome "LivreTV" na tela inicial. O modo desenvolvedor só aceita um app por vez: rodar o `instalar.ps1` de novo substitui a versão anterior.

## Controles

| Onde | Botão | Ação |
|---|---|---|
| Abas | `Esquerda` / `Direita` | Trocar de seção |
| Abas | `Baixo` ou `OK` | Entrar na seção |
| Categorias | `*` | Abrir Configurações |
| Grade | `OK` | Assistir (ou ver episódios, em Séries) |
| Grade de canais | `*` | Favoritar ou desfavoritar |
| Player ao vivo | `Cima` / `Baixo` | Próximo / anterior canal |
| Player ao vivo | `*` | Favoritar o canal atual |
| Qualquer player | `Voltar` | Sair do player |

## Estrutura

```
manifest                 nome, versão, ícones
source/main.brs          inicia o app e recebe a lista enviada pelo computador
components/
  MainScene.xml/.brs     abas, categorias, grades, episódios, player, configurações
  PlaylistTask.xml/.brs  baixa a M3U e separa em ao vivo / filmes / séries
  TabItem.xml/.brs       aba do menu superior
  GroupItem.xml/.brs     item da lista de categorias
  ChannelItem.xml/.brs   cartão de canal ao vivo
  PosterItem.xml/.brs    cartão vertical de filme ou série
  EpisodeItem.xml/.brs   linha da lista de episódios
  KeyHints.xml/.brs      barra de dicas com os botões do controle
  WebConfigTask.xml/.brs servidor HTTP local (porta 8888) da configuração pelo celular
  PhoneSetup.xml/.brs    cartão com o QR Code da configuração pelo celular
  QRCode.xml/.brs        gerador de QR Code em BrightScript
  Utils.brs              funções auxiliares
web/index.html           página aberta no celular
images/                  ícone, splash e bordas (scripts/gerar-imagens.ps1)
images/icons/            ícones Material Symbols (scripts/gerar-icones.mjs)
scripts/                 instalar, enviar lista, gerar imagens e ícones
```

Para mudar cores ou o ícone do app, edite `scripts/gerar-imagens.ps1` e rode de novo.
Para trocar ou adicionar ícones, edite a lista em `scripts/gerar-icones.mjs` e rode `npm install` e depois `npm run icones`.

## Ícones

Os ícones são do [Material Symbols](https://fonts.google.com/icons) (estilo Rounded), do Google, distribuídos sob a [licença Apache 2.0](https://www.apache.org/licenses/LICENSE-2.0).

## Loja do Roku

Para publicar na Channel Store é preciso uma conta de desenvolvedor Roku (gratuita) e passar pela certificação. A Roku costuma recusar players de IPTV genéricos, e qualquer app que pareça facilitar o acesso a conteúdo sem licença é rejeitado. Para uso próprio, a instalação acima basta.

## Próximos passos

- Busca de canais, filmes e séries
- Continuar assistindo filmes e episódios de onde parou
- Guia de programação (EPG / XMLTV)
- Suporte a login Xtream Codes (servidor + usuário + senha)
- Várias listas salvas
