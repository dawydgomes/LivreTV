<p align="center">
  <img src="docs/banner.svg" alt="LivreTV: player de IPTV gratuito para Roku" width="100%">
</p>

<p align="center">
  <img alt="Roku" src="https://img.shields.io/badge/Roku-6f1ab1?style=flat-square&logo=roku&logoColor=white">
  <img alt="BrightScript" src="https://img.shields.io/badge/BrightScript-17a2d8?style=flat-square">
  <img alt="SceneGraph" src="https://img.shields.io/badge/SceneGraph-1246b8?style=flat-square">
  <img alt="Versão 1.2" src="https://img.shields.io/badge/vers%C3%A3o-1.2-0a0e13?style=flat-square">
  <img alt="Material Symbols" src="https://img.shields.io/badge/%C3%ADcones-Material%20Symbols-4285f4?style=flat-square&logo=google&logoColor=white">
</p>

<p align="center">
  Player de IPTV gratuito para Roku, com visual de central de mídia.<br>
  Entre com o <b>login do seu provedor</b>, cole um <b>link M3U</b> ou comece com uma <b>lista gratuita</b> de canais abertos.<br>
  Tudo separado em <b>TV ao vivo</b>, <b>Filmes</b> e <b>Séries</b>.
</p>

---

## 📺 Telas

<p align="center">
  <img src="docs/prints/inicio.jpg" alt="Tela Início do LivreTV na TV: blocos de TV ao vivo, Filmes e Séries, atalhos e canais favoritos" width="100%">
  <br><b>Início</b>: todas as opções em um só lugar
</p>

<table>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/prints/ao-vivo.jpg" alt="TV ao vivo: categorias em português à esquerda e grade de canais com logos">
      <p align="center"><b>TV ao vivo</b>: categorias com ícones e grade de canais</p>
    </td>
    <td width="50%" valign="top">
      <img src="docs/prints/login.jpg" alt="Tela de login com campos Servidor, Usuário e Senha e QR Code para preencher pelo celular">
      <p align="center"><b>Login</b>: servidor, usuário e senha (ou código)</p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/prints/configuracoes.jpg" alt="Configurações: lista atual, conteúdo, opções de login, link M3U, listas gratuitas e QR Code">
      <p align="center"><b>Configurações</b>: lista atual, conta e QR Code</p>
    </td>
    <td width="50%" valign="top">
      <img src="docs/prints/listas-gratuitas.jpg" alt="Diálogo de listas gratuitas: canais abertos do Brasil e do mundo">
      <p align="center"><b>Listas gratuitas</b>: canais abertos prontos para usar</p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="docs/prints/carregando.jpg" alt="Tela de carregamento com anel animado, etapa atual e barra de progresso">
      <p align="center"><b>Carregando</b>: anel animado, etapa atual e progresso</p>
    </td>
    <td width="50%" valign="top" align="center">
      <img src="docs/prints/celular.png" alt="Página de configuração aberta no celular, com abas Usuário, Código, Link M3U e Grátis" width="62%">
      <p align="center"><b>Pelo celular</b>: sem digitar no controle</p>
    </td>
  </tr>
</table>

## ✨ Recursos

**🔐 Listas com login**
- **Xtream Codes**: servidor + usuário + senha, ou servidor + **código** (o código vale como usuário e senha)
- Mostra a validade da conta e quantas telas ela permite
- Carrega só as categorias no login; canais, filmes e episódios vêm quando você abre cada uma. Listas com centenas de milhares de títulos abrem em segundos
- Link de painel (`get.php?username=...&password=...`) vira login automaticamente

**📃 Listas M3U**
- Por link, por arquivo enviado do celular (até 100 MB) ou pelo computador
- Separa sozinho canais, filmes e séries, e agrupa episódios (`S01E02`, `S1 E2`...)
- Download sem tempo limite fixo, com progresso em MB
- Respeita `#EXTVLCOPT:http-user-agent` e `http-referrer`

**🆓 Listas gratuitas**
- Canais abertos do Brasil e do mundo ([iptv-com](https://github.com/iptv-com/iptv/tree/main/lists)) e do Brasil ([iptv-org](https://github.com/iptv-org/iptv)), prontas para usar
- Categorias em inglês dessas listas aparecem em português

**🎨 Interface**
- Tela **Início** com blocos grandes para TV ao vivo, Filmes e Séries, mais Configurações, Entrar com login, Listas gratuitas e Minhas listas
- Ícones [Material Symbols](https://fonts.google.com/icons) do Google, inclusive por categoria (notícias, esportes, música, infantil...)
- Filmes e séries com nota, ano, gênero, sinopse e a capa ao fundo
- Carregamento com anel animado, etapa atual e barra de progresso
- Relógio, data e saudação na tela inicial

**▶️ Reprodução**
- Ao vivo: troca de canal com **Cima/Baixo**, favoritos com `*`, tenta `.m3u8` antes de `.ts`
- Filmes e séries: barra nativa do Roku (avançar, voltar, pausar) e próximo episódio automático

**📱 Configuração pelo celular**
- A TV mostra um QR Code; a página aberta no celular tem abas para usuário e senha, código, link M3U e listas grátis
- **Minhas listas**: as 6 últimas listas usadas ficam salvas para trocar sem digitar

## 🚀 Instalar no seu Roku

O LivreTV é instalado em **modo desenvolvedor** (uso próprio).

1. **Ative o modo desenvolvedor**: no controle, aperte `Home` 3x, `Cima` 2x, `Direita`, `Esquerda`, `Direita`, `Esquerda`, `Direita`. Aceite os termos, crie uma senha e anote o **IP** que aparece na tela.
2. **Instale** pelo PowerShell, dentro desta pasta:
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\instalar.ps1 -RokuIP 192.168.0.50 -Senha SUA_SENHA
   ```
3. **Escolha a lista**: na TV, use **Entrar com login**, **Listas gratuitas** ou, em **Configurações**, digite um link M3U. Para não digitar no controle, aponte a câmera do celular para o QR Code (celular e TV no mesmo Wi-Fi).

<details>
<summary><b>Dicas: listas grandes, servidores que recusam o Roku e envio pelo computador</b></summary>

<br>

- **Prefira o login** se tiver usuário e senha do provedor: ele não tem limite de tamanho. Uma lista M3U completa de painel pode ter centenas de milhares de títulos; nesse caso o LivreTV carrega todos os canais ao vivo e os primeiros 20.000 filmes e episódios (`maxVod` em `PlaylistTask.brs`).
- **Servidor que não entrega para o Roku**: baixe a lista no navegador do celular e use **Enviar arquivo para a TV** na página do QR Code. O celular já enxuga a lista antes de enviar.
- **Pelo computador**:
  ```powershell
  powershell -ExecutionPolicy Bypass -File scripts\enviar-lista.ps1 -RokuIP 192.168.0.50 -Url "http://seu-provedor/lista.m3u"
  ```
  Se der erro, no Roku vá em *Configurações > Sistema > Configurações avançadas do sistema > Controle por apps móveis* e deixe **Permissivo**.

O app continua instalado depois de desligar o Roku. O modo desenvolvedor aceita um app por vez: rodar o `instalar.ps1` de novo substitui a versão anterior.

</details>

## 🎮 Controles

| Onde | Botão | Ação |
|---|---|---|
| Início | Setas e `OK` | Escolher e abrir um bloco |
| Início | `Voltar` | Sair do app |
| Categorias e Configurações | `Voltar` | Voltar ao Início |
| Categorias | `*` | Abrir Configurações |
| Grade | `OK` | Assistir (ou ver episódios, em Séries) |
| Grade de canais | `*` | Favoritar ou desfavoritar |
| Player ao vivo | `Cima` / `Baixo` | Próximo / anterior canal |
| Player ao vivo | `*` | Favoritar o canal atual |
| Qualquer player | `Voltar` | Sair do player |
| Carregando | `Voltar` | Desistir da lista nova e voltar à anterior |

## 🧩 Como funciona

<details>
<summary><b>Como ele separa canais, filmes e séries</b></summary>

<br>

1. Links no padrão Xtream (`/live/`, `/movie/`, `/series/`) dizem o tipo direto.
2. Fora isso, só vira filme ou série o que aponta para um arquivo de vídeo (`.mp4`, `.mkv`, `.avi`, `.mov`, `.webm`). Categorias como "Filmes e Séries" com links de transmissão continuam em **Ao vivo**.
3. Arquivos com `S01E02` no nome, ou em categorias com "série"/"temporada", vão para **Séries**. O resto vai para **Filmes**.

</details>

<details>
<summary><b>Estrutura do projeto</b></summary>

<br>

```
manifest                  nome, versão, ícones
source/main.brs           inicia o app e recebe a lista enviada pelo computador
components/
  MainScene.xml/.brs      Início, categorias, grades, episódios, login, player, configurações
  PlaylistTask.xml/.brs   baixa a M3U e separa em ao vivo / filmes / séries
  XtreamTask.xml/.brs     login Xtream e categorias, itens e episódios sob demanda
  HomeTile.xml/.brs       bloco grande da tela Início (TV ao vivo, Filmes, Séries)
  ActionTile.xml/.brs     bloco menor da tela Início (Configurações, login, listas)
  MenuItem.xml/.brs       linha de menu com ícone e valor (login, configurações, boas-vindas)
  LoadingSpinner.xml/.brs anel de carregamento animado
  GroupItem.xml/.brs      item da lista de categorias
  ChannelItem.xml/.brs    cartão de canal ao vivo
  PosterItem.xml/.brs     cartão vertical de filme ou série
  EpisodeItem.xml/.brs    linha da lista de episódios
  KeyHints.xml/.brs       barra de dicas com os botões do controle
  WebConfigTask.xml/.brs  servidor HTTP local (porta 8888) da configuração pelo celular
  PhoneSetup.xml/.brs     cartão com o QR Code da configuração pelo celular
  QRCode.xml/.brs         gerador de QR Code em BrightScript
  Utils.brs               funções auxiliares, listas salvas e tradução de categorias
web/index.html            página aberta no celular
images/                   ícone, splash e bordas (scripts/gerar-imagens.ps1)
                          anel de carregamento, blocos do Início e sombras (scripts/gerar-graficos.mjs)
images/icons/             ícones Material Symbols (scripts/gerar-icones.mjs)
scripts/                  instalar, enviar lista, gerar imagens, gráficos e ícones
docs/                     banner e prints deste README
```

- Cores e ícone do app: edite `scripts/gerar-imagens.ps1` e rode de novo.
- Anel de carregamento e blocos do Início: `npm install` e `npm run graficos`.
- Ícones: edite a lista em `scripts/gerar-icones.mjs` e rode `npm run icones`.

</details>

## 🗺️ Próximos passos

- [ ] Busca de canais, filmes e séries
- [ ] Continuar assistindo de onde parou
- [ ] Guia de programação (EPG / XMLTV)
- [ ] Portal MAC (Stalker)

## ⚖️ Avisos

- O LivreTV **não inclui nem vende conteúdo**. Use apenas listas e serviços que você tem direito de acessar.
- As listas gratuitas apontam para transmissões públicas agregadas pelos projetos iptv-com e iptv-org; a disponibilidade e os direitos de cada canal são de responsabilidade dos respectivos projetos e emissoras.
- **Loja do Roku**: a publicação na Roku Streaming Store exige certificação, e o acordo de distribuição da Roku restringe apps em que o usuário digita endereços web. Por isso o LivreTV é distribuído para uso próprio, em modo desenvolvedor.
- Ícones: [Material Symbols](https://fonts.google.com/icons) (estilo Rounded), do Google, sob a [licença Apache 2.0](https://www.apache.org/licenses/LICENSE-2.0).
