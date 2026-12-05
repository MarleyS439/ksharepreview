<div align="center">
  <img src="data/ksharepreview.svg" width="96" height="96" alt="Ícone do KSharePreview" />
  <h1>KSharePreview</h1>
  <p><strong>Veja como qualquer link vai aparecer ao ser compartilhado, direto no KDE Plasma</strong></p>
  <p>
    <a href="https://github.com/MarleyS439/ksharepreview/releases/latest"><img src="https://img.shields.io/github/v/release/MarleyS439/ksharepreview" alt="Última versão" /></a>
    <img src="https://img.shields.io/badge/Desktop-KDE%20Plasma%206-1D99F3.svg" alt="KDE Plasma 6" />
    <img src="https://img.shields.io/badge/Python-3.11%2B-3776AB.svg" alt="Python 3.11+" />
    <img src="https://img.shields.io/badge/Qt-6.6%2B%20%2F%20Kirigami-41CD52.svg" alt="Qt 6.6+ / Kirigami" />
    <a href="LICENSE"><img src="https://img.shields.io/badge/Licen%C3%A7a-Propriet%C3%A1ria%2C%20uso%20gratuito-lightgrey.svg" alt="Licença: proprietária, uso gratuito" /></a>
  </p>
  <p>
    <a href="https://marleys439.github.io/ksharepreview/"><strong>Site</strong></a> ·
    <a href="#instalação"><strong>Instalar</strong></a> ·
    <a href="https://github.com/MarleyS439/ksharepreview/releases/latest"><strong>Download</strong></a> ·
    <a href="https://marleys439.github.io/">Mais apps</a> ·
    <a href="README.md">English</a>
  </p>
</div>

---

O **KSharePreview** é um aplicativo leve e nativo para o **KDE Plasma 6** (**Python / PySide6 / Kirigami / Breeze**) que mostra como um link vai aparecer quando for compartilhado em redes sociais e aplicativos de conversa. Cole uma URL e ele lê os metadados OpenGraph, Twitter/X Card e HTML da página, mostra a prévia dos cards de compartilhamento, lista todos os banners e ícones e permite copiar ou salvar o que encontrou.

A interface está disponível em **inglês** e **português do Brasil**, escolhida automaticamente pelo idioma do sistema.

## Capturas de tela

<p align="center">
  <img src="docs/screenshots/preview.png" width="49%" alt="Prévia dos cards de compartilhamento grande e compacto" />
  <img src="docs/screenshots/images.png" width="49%" alt="Banners e ícones encontrados na página, com o tamanho de cada um" />
  <img src="docs/screenshots/metadata-dark.png" width="49%" alt="Todas as meta tags no Breeze Escuro" />
  <img src="docs/screenshots/preview-dark.png" width="49%" alt="Prévia dos cards no Breeze Escuro" />
</p>

As capturas mostram a interface em inglês; com o sistema em português, todos os textos aparecem em português.

## Recursos

1. **Pré-visualização:** o link como **card grande** (como no X, Discord e Telegram) e como **card compacto** (como no WhatsApp, Slack e LinkedIn), com banner, nome do site, título, descrição, tipo de card, endereço e a cor de tema da página. Em janelas largas, os dois cards aparecem lado a lado.
2. **Banners e imagens:** todas as imagens que a página declara (`og:image`, `og:image:secure_url`, `twitter:image`, `apple-touch-icon` e o favicon), com o tamanho real em pixels e o endereço. Cada uma pode ser copiada, salva em arquivo ou aberta no navegador.
3. **Metadados:** todas as tags `og:*`, `twitter:*` e `<meta>`, além de `<title>`, `rel=canonical` e `rel=icon`, agrupadas por tipo. Um filtro reduz a lista enquanto você digita e cada valor tem um botão de copiar. **Copiar JSON** copia tudo o que foi encontrado.
4. **Feito para sites que bloqueiam robôs:** quando um site responde 400, 403, 406 ou 429, o pedido é repetido com outros user agents comuns, e páginas que respondem com erro mas ainda trazem tags OpenGraph são lidas mesmo assim. Redirecionamentos são seguidos e o endereço final é mostrado.
5. **Rápido de usar:** cole com um clique, pressione Enter para analisar, escolha um dos links recentes ou passe uma URL na linha de comando.

## Instalação

Execute no terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/MarleyS439/ksharepreview/main/install.sh | bash
```

O instalador mostra o que vai fazer e pergunta antes de mudar qualquer coisa. Ele instala só para o seu usuário, em `~/.local` (programa, traduções, lançador, item no menu, ícone e metadados AppStream), nunca usa `sudo` e pode ser executado de novo para atualizar. Se faltar alguma dependência, ele para e mostra o comando exato para a sua distribuição (Arch, Debian/Ubuntu, Fedora ou openSUSE), para você mesmo executar.

As opções vão depois de `bash -s --`:

```bash
# Ver o que seria feito, sem mudar nada
curl -fsSL https://raw.githubusercontent.com/MarleyS439/ksharepreview/main/install.sh | bash -s -- --dry-run
# Desinstalar
curl -fsSL https://raw.githubusercontent.com/MarleyS439/ksharepreview/main/install.sh | bash -s -- --uninstall
```

`--yes` pula a confirmação, `--prefix PASTA` instala em outro lugar que não `~/.local` e `--ref vX.Y.Z` instala uma versão específica. A partir de um clone deste repositório, use `./install.sh` (com as mesmas opções) e `./uninstall.sh`. Uma instalação da versão 0.1.0 feita com pip ou pipx é detectada e substituída.

### Dependências

Python 3.11+, PySide6 6.6+ (da sua distribuição, não do pip, para conseguir carregar o Kirigami do sistema), `requests`, Kirigami (KDE Frameworks 6), QtQuick.Dialogs e, para a aparência nativa do Breeze, o estilo KDE para Qt Quick. No KDE Plasma 6, a maior parte já vem instalada.

| Distribuição | Comando |
| --- | --- |
| Arch, CachyOS, EndeavourOS, Manjaro | `sudo pacman -S --needed python pyside6 python-requests kirigami qt6-declarative qqc2-desktop-style` |
| Debian, Ubuntu, KDE neon | `sudo apt install python3 python3-pyside6.qtcore python3-pyside6.qtgui python3-pyside6.qtwidgets python3-pyside6.qtnetwork python3-pyside6.qtqml python3-pyside6.qtquick python3-pyside6.qtquickcontrols2 python3-requests qml6-module-org-kde-kirigami qml6-module-qtquick-dialogs qml6-module-org-kde-desktop` |
| Fedora | `sudo dnf install python3 python3-pyside6 python3-requests kf6-kirigami qt6-qtdeclarative kf6-qqc2-desktop-style` |
| openSUSE | `sudo zypper install python3 python3-pyside6 python3-requests kf6-kirigami-imports qt6-declarative-imports kf6-qqc2-desktop-style` |

## Como usar

Abra o **KSharePreview** pelo menu de aplicativos, cole ou digite um endereço (`example.com` basta; o `https://` é adicionado para você) e pressione **Enter** ou **Analisar**. Também é possível abrir já com um link:

```bash
ksharepreview https://example.com
```

`ksharepreview --version` mostra a versão.

## Privacidade

O KSharePreview não tem conta, telemetria nem verificação de atualizações. Ele só se conecta aos endereços que você pede para analisar:

* **Analisar** baixa a página do endereço informado (seguindo redirecionamentos). O primeiro pedido usa o user agent de um navegador de desktop e pede a página no idioma da interface; se o site recusar, são feitos até mais três pedidos com outros user agents comuns (WhatsApp, o robô de prévia de links do Facebook e um genérico).
* Depois que a página é lida, as imagens que ela declara (banners, apple-touch-icon e favicon; se a página não declarar ícone, `/favicon.ico` do mesmo site) são baixadas para serem exibidas e medidas.
* **Salvar imagem…** baixa a imagem de novo e grava no arquivo que você escolheu. **Abrir** e **Abrir link** passam o endereço para o seu navegador. **Colar** lê a área de transferência só quando você clica.
* A lista de links recentes fica só na memória e some quando você fecha o aplicativo. O KSharePreview não salva configurações nem histórico; os únicos arquivos que ele grava são as imagens que você escolhe salvar.

O instalador baixa este repositório do GitHub quando não é executado a partir de um clone.

## Desenvolvimento

```bash
git clone https://github.com/MarleyS439/ksharepreview.git
cd ksharepreview
python3 -m ksharepreview.main https://example.com   # executar a partir do código-fonte
python3 -m unittest discover -s tests -v            # executar os testes
```

* **Traduções:** o inglês é o idioma de origem. O código Python marca os textos com `_("…")` (de `ksharepreview/i18n.py`) e o QML com `l10n.tr("…")`. O catálogo em português do Brasil é `ksharepreview/locale/pt_BR.po`; ele é lido diretamente na inicialização, então não há nada para compilar. O idioma segue `LANGUAGE`, `LC_ALL`, `LC_MESSAGES` e `LANG`, como qualquer programa gettext; experimente `LANG=en_US.UTF-8 python3 -m ksharepreview.main`. Os testes falham se faltar algum texto no catálogo ou se o catálogo tiver entradas sem uso.
* **Capturas de tela:** `tools/screenshots.sh` gera de novo `docs/screenshots/` (1152×720, Breeze Claro e Breeze Escuro, em inglês) com a janela real do aplicativo, sem tela e com uma pasta pessoal temporária. A página exibida é um exemplo servido em `127.0.0.1`, então nada é baixado da Internet.

A licença permite executar o código-fonte oficial, sem alterações, para uso próprio. Veja o [CONTRIBUTING.md](CONTRIBUTING.md) para relatar problemas ou enviar alterações.

## Licença

Copyright © 2026 MarleyS439. Todos os direitos reservados.

A partir da versão 0.2.0, o KSharePreview é **software proprietário**. Qualquer pessoa, inclusive empresas, pode baixá-lo, instalá-lo e usá-lo gratuitamente, em quantos computadores quiser. **Não** é permitido redistribuí-lo (inclusive no AUR, Flathub, PyPI ou lojas de aplicativos), vendê-lo, modificá-lo, criar versões derivadas ou reaproveitar o código em outros projetos sem autorização por escrito. O código-fonte é público apenas para consulta e avaliação de segurança. Veja o arquivo [LICENSE](LICENSE) para os termos completos (em inglês, com tradução para o português); para pedir outras autorizações, abra uma issue.

A versão 0.1.0 foi publicada sob a licença MIT, e as cópias dessa versão obtidas sob ela continuam sob a licença MIT.

As bibliotecas de terceiros usadas pelo KSharePreview (Python, Qt, PySide6, KDE Frameworks, requests) continuam sob suas próprias licenças. Veja [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
