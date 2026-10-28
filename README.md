# LivreTV

Player de IPTV gratuito para Roku. O app não vem com canais: você adiciona o endereço de uma lista **M3U** (do seu provedor, ou uma lista pública de canais abertos) e ele organiza tudo por categoria.

## O que já funciona

- Categorias na lateral (a partir do `group-title` da lista) e grade de canais com logo
- Favoritos (botão `*` no controle), salvos no aparelho
- Player em tela cheia: **Cima/Baixo** trocam de canal, **OK** mostra as informações, **Play** pausa
- Tenta `.m3u8` automaticamente quando o link é `.ts` (padrão de muitos servidores)
- Respeita `#EXTVLCOPT:http-user-agent` e `http-referrer` da lista
- Lista enviada pelo computador, sem precisar digitar no controle

## Instalar no seu Roku (modo desenvolvedor)

1. **Ative o modo desenvolvedor** no Roku: com o controle, aperte
   `Home` 3x, `Cima` 2x, `Direita`, `Esquerda`, `Direita`, `Esquerda`, `Direita`.
   Aceite os termos, crie uma senha e anote o **IP** que aparece na tela. O Roku vai reiniciar.
2. **Instale** pelo PowerShell, dentro desta pasta:
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\instalar.ps1 -RokuIP 192.168.0.50 -Senha SUA_SENHA
   ```
3. **Envie sua lista** (opcional; também dá para digitar no app):
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\enviar-lista.ps1 -RokuIP 192.168.0.50 -Url "http://seu-provedor/lista.m3u"
   ```
   Se der erro, no Roku vá em *Configurações > Sistema > Configurações avançadas do sistema > Controle por apps móveis* e deixe **Permissivo**.

O app fica instalado mesmo depois de desligar o Roku, com o nome "LivreTV" na tela inicial. O modo desenvolvedor só aceita um app por vez: rodar o `instalar.ps1` de novo substitui a versão anterior.

## Controles

| Onde | Botão | Ação |
|---|---|---|
| Categorias | `*` | Configurações (trocar ou recarregar a lista) |
| Grade | `OK` | Assistir |
| Grade | `*` | Favoritar ou desfavoritar |
| Player | `Cima` / `Baixo` | Próximo / anterior canal |
| Player | `*` | Favoritar o canal atual |
| Player | `Voltar` | Sair do player |

## Estrutura

```
manifest                 nome, versão, ícones
source/main.brs          inicia o app e recebe a lista enviada pelo computador
components/
  MainScene.xml/.brs     telas: categorias, grade, player, configurações
  PlaylistTask.xml/.brs  baixa e interpreta a M3U em segundo plano
  ChannelItem.xml/.brs   cartão de canal
  GroupItem.xml/.brs     item da lista de categorias
  Utils.brs              funções auxiliares
images/                  geradas por scripts/gerar-imagens.ps1
scripts/                 instalar, enviar lista, gerar imagens
```

Para mudar cores ou o nome do ícone, edite `scripts/gerar-imagens.ps1` e rode de novo.

## Loja do Roku

Para publicar na Channel Store é preciso uma conta de desenvolvedor Roku (gratuita) e passar pela certificação. A Roku costuma recusar players de IPTV genéricos, e qualquer app que pareça facilitar o acesso a conteúdo sem licença é rejeitado. Para uso próprio, a instalação acima basta.

## Próximos passos

- Busca de canais
- Guia de programação (EPG / XMLTV)
- Suporte a login Xtream Codes (servidor + usuário + senha)
- Várias listas salvas
