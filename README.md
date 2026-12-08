# LivreTV

Player de IPTV gratuito para Roku. O app não vem com canais: você entra com o **login do seu provedor** (servidor + usuário e senha, ou código), adiciona o endereço de uma lista **M3U**, ou escolhe uma das **listas gratuitas** de canais abertos. Ele separa tudo em **TV ao vivo**, **Filmes** e **Séries**.

## O que já funciona

- Visual de central de mídia com ícones Material Symbols: tela **Início** com todas as opções (blocos grandes para TV ao vivo, Filmes e Séries; Configurações, Entrar com login, Listas gratuitas e Minhas listas), canais favoritos, dados da conta, relógio e data no canto
- **Login Xtream Codes**: servidor + usuário + senha, ou servidor + código (o código vale como usuário e senha). Mostra a validade da conta e quantas telas ela permite
- Com login, a TV baixa só as categorias; os itens de cada categoria e os episódios de cada série vêm do servidor quando você abre. Listas com centenas de milhares de títulos abrem em segundos, sem o limite de 20.000 da lista M3U
- Link M3U de painel (`get.php?username=...&password=...`) entra automaticamente como login
- **Listas gratuitas** prontas: canais abertos do Brasil e do mundo ([iptv-com](https://github.com/iptv-com/iptv/tree/main/lists)) e do Brasil ([iptv-org](https://github.com/iptv-org/iptv))
- **Minhas listas**: as últimas 6 listas usadas ficam salvas para trocar sem digitar de novo
- Filmes e séries mostram nota, ano, gênero e sinopse (quando o servidor manda), com a capa ao fundo
- Carregamento com anel animado, etapa atual ("Baixando a lista... 12,4 MB", "Carregando categorias de filmes...") e barra de progresso
- Categorias na lateral (a partir do `group-title` da lista ou das categorias do servidor), com ícone escolhido pelo nome da categoria
- Ao vivo: grade de canais com logo, favoritos (botão `*`), troca de canal com **Cima/Baixo** no player
- Filmes: grade de pôsteres; o player usa a barra nativa do Roku (avançar, voltar, pausar)
- Séries: episódios agrupados por série (reconhece `S01E02`, `S1 E2`...), com o próximo episódio tocando sozinho
- Configurações: lista atual, conta, quantos canais/filmes/séries ela tem, login, link M3U, listas gratuitas, minhas listas e recarregar
- Tenta `.m3u8` automaticamente quando o link é `.ts` (padrão de muitos servidores)
- Respeita `#EXTVLCOPT:http-user-agent` e `http-referrer` da lista
- Configuração pelo celular: a TV mostra um QR Code, você abre a página no navegador e entra com usuário e senha, código, link da lista, arquivo `.m3u` ou uma lista gratuita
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
3. **Configure a lista**: na tela de boas-vindas ou em **Configurações**, escolha **Entrar com usuário e senha**, **Entrar com código**, **Digitar link da lista M3U** ou **Listas gratuitas**. Para não digitar no controle, aponte a câmera do celular para o QR Code: abre uma página com as mesmas opções. O celular precisa estar no mesmo Wi-Fi; se preferir, digite no navegador o endereço que aparece embaixo do código (ex.: `192.168.0.50:8888`).

   Se o servidor da lista não entregar para o Roku (alguns só respondem a certos apps), baixe a lista no navegador do celular e use **Enviar arquivo para a TV** na mesma página (até 100 MB). O arquivo fica guardado no cache do Roku; se o sistema limpar o cache, é só enviar de novo.

   Se você tem usuário e senha do provedor, prefira o login: ele não tem esse limite. Listas Xtream completas em M3U costumam ter centenas de milhares de filmes e episódios, mais do que o Roku aguenta na memória. O LivreTV carrega todos os canais ao vivo e os primeiros 20.000 filmes e episódios (`maxVod` em `PlaylistTask.brs`). Quando a lista passa pelo celular, ele já faz esse corte e tira atributos sem uso antes de enviar, e a TV recebe um arquivo bem menor.

   Também dá para mandar a lista pelo computador:
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\enviar-lista.ps1 -RokuIP 192.168.0.50 -Url "http://seu-provedor/lista.m3u"
   ```
   Se der erro, no Roku vá em *Configurações > Sistema > Configurações avançadas do sistema > Controle por apps móveis* e deixe **Permissivo**.

O app fica instalado mesmo depois de desligar o Roku, com o nome "LivreTV" na tela inicial. O modo desenvolvedor só aceita um app por vez: rodar o `instalar.ps1` de novo substitui a versão anterior.

## Controles

| Onde | Botão | Ação |
|---|---|---|
| Início | Setas | Escolher um bloco (TV ao vivo, Filmes, Séries, Configurações, login, listas, favoritos) |
| Início | `OK` | Abrir |
| Início | `Voltar` | Sair do app |
| Categorias e Configurações | `Voltar` | Voltar ao Início |
| Categorias | `*` | Abrir Configurações |
| Categorias | `OK` | Tentar de novo, se a categoria deu erro ao carregar |
| Grade | `OK` | Assistir (ou ver episódios, em Séries) |
| Grade de canais | `*` | Favoritar ou desfavoritar |
| Player ao vivo | `Cima` / `Baixo` | Próximo / anterior canal |
| Player ao vivo | `*` | Favoritar o canal atual |
| Qualquer player | `Voltar` | Sair do player |
| Carregando | `Voltar` | Desistir da lista nova e voltar à anterior |

## Estrutura

```
manifest                 nome, versão, ícones
source/main.brs          inicia o app e recebe a lista enviada pelo computador
components/
  MainScene.xml/.brs     Início, categorias, grades, episódios, login, player, configurações
  PlaylistTask.xml/.brs  baixa a M3U e separa em ao vivo / filmes / séries
  XtreamTask.xml/.brs    login Xtream e categorias, itens e episódios sob demanda
  HomeTile.xml/.brs      bloco grande da tela Início (TV ao vivo, Filmes, Séries)
  ActionTile.xml/.brs    bloco menor da tela Início (Configurações, login, listas)
  MenuItem.xml/.brs      linha de menu com ícone e valor (login, configurações, boas-vindas)
  LoadingSpinner.xml/.brs anel de carregamento animado
  GroupItem.xml/.brs     item da lista de categorias
  ChannelItem.xml/.brs   cartão de canal ao vivo
  PosterItem.xml/.brs    cartão vertical de filme ou série
  EpisodeItem.xml/.brs   linha da lista de episódios
  KeyHints.xml/.brs      barra de dicas com os botões do controle
  WebConfigTask.xml/.brs servidor HTTP local (porta 8888) da configuração pelo celular
  PhoneSetup.xml/.brs    cartão com o QR Code da configuração pelo celular
  QRCode.xml/.brs        gerador de QR Code em BrightScript
  Utils.brs              funções auxiliares e listas salvas (M3U ou login)
web/index.html           página aberta no celular
images/                  ícone, splash e bordas (scripts/gerar-imagens.ps1)
                         anel de carregamento, blocos do Início e sombras (scripts/gerar-graficos.mjs)
images/icons/            ícones Material Symbols (scripts/gerar-icones.mjs)
scripts/                 instalar, enviar lista, gerar imagens e ícones
```

Para mudar cores ou o ícone do app, edite `scripts/gerar-imagens.ps1` e rode de novo. Os gráficos vetoriais (anel de carregamento, blocos do Início) ficam em `scripts/gerar-graficos.mjs`: rode `npm run graficos`.
Para trocar ou adicionar ícones, edite a lista em `scripts/gerar-icones.mjs` e rode `npm install` e depois `npm run icones`.

## Ícones

Os ícones são do [Material Symbols](https://fonts.google.com/icons) (estilo Rounded), do Google, distribuídos sob a [licença Apache 2.0](https://www.apache.org/licenses/LICENSE-2.0).

## Loja do Roku

Para publicar na Channel Store é preciso uma conta de desenvolvedor Roku (gratuita) e passar pela certificação. A Roku costuma recusar players de IPTV genéricos, e qualquer app que pareça facilitar o acesso a conteúdo sem licença é rejeitado. Para uso próprio, a instalação acima basta.

## Próximos passos

- Busca de canais, filmes e séries
- Continuar assistindo filmes e episódios de onde parou
- Guia de programação (EPG / XMLTV)
- Portal MAC (Stalker)
