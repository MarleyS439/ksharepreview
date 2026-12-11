(function () {
  const root = document.documentElement;
  const themeBtn = document.getElementById("themeToggle");
  const themeLabel = document.getElementById("themeLabel");
  const sunIcon = document.getElementById("themeIconSun");
  const moonIcon = document.getElementById("themeIconMoon");
  const langBtn = document.getElementById("langToggle");
  const langLabel = document.getElementById("langLabel");

  const previewImg = document.getElementById("previewImage");
  const lightbox = document.getElementById("lightbox");
  const lightboxImg = document.getElementById("lightboxImg");
  const lightboxClose = document.getElementById("lightboxClose");

  // English comes from the page itself; these are the texts that are not in
  // the markup, plus the Portuguese translation.
  const extra = {
    en: {
      themeLight: "Light",
      themeDark: "Dark",
      btnCopied: "Copied",
      altPreview: "KSharePreview window showing a link as a large card and as a compact card",
      altImages: "Banners and icons found on the page, with their sizes and buttons to copy, save or open them",
      altMetadata: "Every meta tag found on the page, grouped by kind, with a filter"
    },
    pt: {
      themeLight: "Claro",
      themeDark: "Escuro",
      btnCopied: "Copiado",
      altPreview: "Janela do KSharePreview mostrando um link como card grande e como card compacto",
      altImages: "Banners e ícones encontrados na página, com o tamanho e botões para copiar, salvar ou abrir",
      altMetadata: "Todas as meta tags encontradas na página, agrupadas por tipo, com filtro"
    }
  };

  const pt = {
    panelBadge: "KDE Plasma 6",
    navFeatures: "Recursos",
    navReads: "O que ele lê",
    navPrivacy: "Privacidade",
    navInstall: "Instalar",
    navApps: "Mais apps",
    heroKicker: "Inspetor de prévias de links · nativo do KDE Plasma · v0.2.0",
    heroTitle: "Veja como qualquer link vai aparecer ao ser compartilhado",
    heroLead: "Cole uma URL e o KSharePreview lê os metadados OpenGraph, Twitter/X Card e HTML da página, mostra a prévia dos cards de compartilhamento, lista todos os banners e ícones com o tamanho real e permite copiar ou salvar o que encontrou. Um aplicativo leve em Python, PySide6 e Kirigami, com a aparência do Breeze.",
    ctaInstall: "Instalar",
    ctaSource: "Código-fonte",
    chipPrivacy: "Sem conta, sem telemetria",
    chipLang: "Inglês e português do Brasil",
    chipFree: "Gratuito para baixar e usar",
    tabPreview: "Pré-visualização",
    tabImages: "Banners e imagens",
    tabMetadata: "Metadados",
    zoomHint: "Clique para ampliar",
    featEyebrow: "O que ele faz",
    featTitle: "Confira um link antes de publicar",
    featSub: "Descubra se o título, a descrição e o banner estão certos e veja exatamente quais tags a página declara, sem publicar nada em lugar nenhum.",
    f1Title: "Cards Grande e Compacto",
    f1Desc: "O link como card grande (como no X, Discord e Telegram) e como card compacto (como no WhatsApp, Slack e LinkedIn), com banner, nome do site, título, descrição, tipo de card, endereço e cor de tema.",
    f2Title: "Banners e Imagens",
    f2Desc: "Todas as imagens que a página declara, do og:image ao favicon, com o tamanho real em pixels e o endereço. Copie o endereço, salve a imagem em um arquivo ou abra no navegador.",
    f3Title: "Todas as Meta Tags",
    f3Desc: "Todas as tags og:*, twitter:* e meta, além de title, canonical e icon, agrupadas por tipo. Um filtro reduz a lista enquanto você digita, cada valor tem um botão de copiar e o Copiar JSON copia tudo.",
    f4Title: "Funciona com Sites Exigentes",
    f4Desc: "Quando um site responde 400, 403, 406 ou 429, o pedido é repetido com outros user agents comuns, e páginas de erro que ainda trazem tags OpenGraph são lidas mesmo assim. Redirecionamentos são seguidos e o endereço final é mostrado.",
    f5Title: "Rápido de Usar",
    f5Desc: "Cole com um clique e pressione Enter; <code>example.com</code> basta. Escolha um dos links recentes ou abra já com um link: <code>ksharepreview https://example.com</code>.",
    f6Title: "Nativo do Plasma",
    f6Desc: "Feito com Kirigami e o estilo KDE para Qt Quick, então acompanha o Breeze Claro ou o Breeze Escuro. A interface fica em inglês ou em português do Brasil, conforme o idioma do sistema.",
    readsEyebrow: "O que ele lê",
    readsTitle: "As tags que as redes sociais e os aplicativos de conversa procuram",
    readsSub: "O título e a descrição vêm primeiro do OpenGraph, depois do Twitter/X e por último do HTML, então você vê qual valor prevalece.",
    r1Desc: "Todas as tags <code>og:*</code>, como <code>og:title</code>, <code>og:description</code>, <code>og:site_name</code>, <code>og:type</code>, <code>og:image</code>, <code>og:image:secure_url</code> e <code>og:image:url</code>.",
    r2Desc: "Todas as tags <code>twitter:*</code>, como <code>twitter:card</code>, <code>twitter:title</code>, <code>twitter:description</code>, <code>twitter:site</code>, <code>twitter:image</code> e <code>twitter:image:src</code>.",
    r3Title: "Metadados HTML",
    r3Desc: "O <code>&lt;title&gt;</code>, todas as outras tags <code>&lt;meta&gt;</code> (como <code>description</code> e <code>theme-color</code>), <code>rel=canonical</code> e <code>rel=icon</code>.",
    r4Title: "Ícones e Banners",
    r4Desc: "Os banners acima, o <code>apple-touch-icon</code> e o favicon (ou <code>/favicon.ico</code>, quando a página não declara ícone), cada um baixado para ser exibido e medido.",
    privEyebrow: "Privacidade",
    privTitle: "Ele só se conecta aos endereços que você pede para analisar",
    privSub: "Sem conta, sem telemetria e sem verificação de atualizações. Estes são todos os pedidos que ele faz.",
    p1Title: "A Página que Você Digitou",
    p1Desc: "Analisar baixa essa página, seguindo redirecionamentos, com o user agent de um navegador de desktop e no idioma da interface. Se o site recusar, são feitos até mais três pedidos com outros user agents comuns (WhatsApp, o robô de prévia de links do Facebook e um genérico).",
    p2Title: "Depois, as Imagens Dela",
    p2Desc: "Os banners e ícones que a página declara são baixados para serem exibidos e medidos. Salvar imagem baixa a imagem de novo e grava no arquivo que você escolheu; Abrir passa o endereço para o seu navegador.",
    p3Title: "Nada Fica Guardado",
    p3Desc: "Os links recentes ficam só na memória e somem quando você fecha o aplicativo. Ele não salva configurações nem histórico, grava só as imagens que você escolhe salvar e lê a área de transferência só quando você clica em Colar.",
    compatEyebrow: "Requisitos",
    compatTitle: "Feito para o KDE Plasma 6",
    compatSub: "No KDE Plasma 6, a maior parte já vem instalada. Se faltar alguma coisa, o instalador para e mostra o comando para a sua distribuição, para você mesmo executar.",
    cColComponent: "Requisito",
    cColDetails: "Detalhes",
    cRowDeskLabel: "Ambiente",
    cRowDeskVal: "Linux com KDE Plasma 6 (Kirigami do KDE Frameworks 6, QtQuick.Dialogs e o estilo KDE para Qt Quick, para a aparência do Breeze).",
    cRowPyLabel: "Python",
    cRowPyVal: "Python 3.11+, <code>requests</code> e PySide6 6.6+ da sua distribuição, não do pip, para conseguir carregar o Kirigami do sistema.",
    cRowLangLabel: "Idioma",
    cRowLangVal: "Inglês e português do Brasil, escolhidos pelo idioma do sistema (<code>LANGUAGE</code>, <code>LC_ALL</code>, <code>LC_MESSAGES</code> e <code>LANG</code>).",
    cRowLicLabel: "Licença",
    cRowLicVal: "Proprietária e gratuita: qualquer pessoa, inclusive empresas, pode baixar, instalar e usar em quantos computadores quiser. Redistribuir, vender ou modificar depende de autorização por escrito. Veja a <a href=\"https://github.com/MarleyS439/ksharepreview/blob/main/LICENSE\" target=\"_blank\" rel=\"noopener noreferrer\">LICENSE</a>.",
    instEyebrow: "Instalação",
    instTitle: "Um comando, só para o seu usuário",
    instSub: "O instalador mostra o que vai fazer e pergunta antes de mudar qualquer coisa. Ele instala em <code>~/.local</code> (programa, traduções, lançador, item no menu, ícone e metadados AppStream), nunca usa <code>sudo</code> e pode ser executado de novo para atualizar. Depois, abra o KSharePreview pelo menu de aplicativos.",
    tabScript: "Script de instalação",
    tabOptions: "Opções",
    tabSource: "Pelo código",
    scriptTitle: "Instalar com curl",
    scriptNote: "Uma instalação da versão 0.1.0 feita com pip ou pipx é detectada e substituída.",
    btnReadScript: "Ler o script",
    optionsTitle: "As opções vão depois de bash -s --",
    optionsNote: "<code>--dry-run</code> mostra o que seria feito sem mudar nada, <code>--uninstall</code> remove o KSharePreview, <code>--ref v0.2.0</code> instala uma versão específica, <code>--yes</code> pula a confirmação, <code>--prefix PASTA</code> instala em outro lugar que não <code>~/.local</code> e <code>--ignore-deps</code> instala mesmo se faltarem dependências.",
    sourceTitle: "Pelo repositório",
    sourceNote: "O mesmo instalador, com as mesmas opções, a partir de uma cópia que você pode ler antes. O <code>./uninstall.sh</code> remove, e o <code>python3 -m ksharepreview.main</code> executa a partir do código-fonte, sem instalar.",
    btnCopy: "Copiar",
    footLicense: "Proprietário, gratuito para baixar e usar",
    footRepo: "Repositório",
    footLicenseLink: "Licença",
    footApps: "Todos os apps",
    footNote: "A versão 0.1.0 foi publicada sob a licença MIT, e as cópias dela obtidas sob essa licença continuam sob a MIT. O KSharePreview é um projeto independente, não feito pelo KDE. KDE® e Plasma® são marcas registradas da KDE e.V."
  };

  // Snapshot of the English texts that ship in the markup.
  const en = {};
  document.querySelectorAll("[data-i18n]").forEach((el) => {
    en[el.getAttribute("data-i18n")] = el.textContent.trim();
  });
  document.querySelectorAll("[data-i18n-html]").forEach((el) => {
    en[el.getAttribute("data-i18n-html")] = el.innerHTML.trim();
  });
  const strings = { en: en, pt: pt };

  let currentLang = "en";
  let currentScreen = "preview";

  function resolvedDark() {
    const mode = root.getAttribute("data-theme");
    if (mode === "dark") return true;
    if (mode === "light") return false;
    return window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches;
  }

  function shotSrc(name) {
    return "screenshots/" + name + (resolvedDark() ? "-dark" : "") + ".png";
  }

  function syncAlt() {
    const key = "alt" + currentScreen.charAt(0).toUpperCase() + currentScreen.slice(1);
    previewImg.alt = extra[currentLang][key] || "";
  }

  function syncShots() {
    document.querySelectorAll("img[data-shot]").forEach((img) => {
      const src = shotSrc(img.getAttribute("data-shot"));
      if (img.getAttribute("src") !== src) img.setAttribute("src", src);
    });
  }

  function syncThemeUI() {
    const isDark = resolvedDark();
    sunIcon.style.display = isDark ? "block" : "none";
    moonIcon.style.display = isDark ? "none" : "block";
    themeLabel.textContent = isDark ? extra[currentLang].themeLight : extra[currentLang].themeDark;
    syncShots();
  }

  function applyLang(lang) {
    currentLang = lang;
    root.setAttribute("data-lang", lang);
    root.lang = lang === "pt" ? "pt-BR" : "en";
    langLabel.textContent = lang === "pt" ? "EN" : "PT";
    const dict = strings[lang];
    document.querySelectorAll("[data-i18n]").forEach((el) => {
      const key = el.getAttribute("data-i18n");
      if (dict[key] !== undefined) el.textContent = dict[key];
    });
    document.querySelectorAll("[data-i18n-html]").forEach((el) => {
      const key = el.getAttribute("data-i18n-html");
      if (dict[key] !== undefined) el.innerHTML = dict[key];
    });
    syncAlt();
    syncThemeUI();
  }

  themeBtn.addEventListener("click", () => {
    root.setAttribute("data-theme", resolvedDark() ? "light" : "dark");
    syncThemeUI();
  });

  if (window.matchMedia) {
    window.matchMedia("(prefers-color-scheme: dark)").addEventListener("change", syncThemeUI);
  }

  langBtn.addEventListener("click", () => {
    applyLang(currentLang === "pt" ? "en" : "pt");
  });

  document.querySelectorAll(".win-tab").forEach((btn) => {
    btn.addEventListener("click", () => {
      currentScreen = btn.getAttribute("data-screen");
      document.querySelectorAll(".win-tab").forEach((b) => {
        const active = b === btn;
        b.classList.toggle("active", active);
        b.setAttribute("aria-selected", active ? "true" : "false");
      });
      previewImg.setAttribute("data-shot", currentScreen);
      syncShots();
      syncAlt();
    });
  });

  document.querySelectorAll(".inst-tab").forEach((btn) => {
    btn.addEventListener("click", () => {
      const target = btn.getAttribute("data-install");
      document.querySelectorAll(".inst-tab").forEach((b) => {
        const active = b === btn;
        b.classList.toggle("active", active);
        b.setAttribute("aria-selected", active ? "true" : "false");
      });
      document.querySelectorAll(".install-pane").forEach((pane) => {
        pane.classList.toggle("active", pane.id === "pane-" + target);
      });
    });
  });

  document.querySelectorAll(".copy-btn").forEach((btn) => {
    btn.addEventListener("click", async () => {
      const codeEl = document.getElementById(btn.getAttribute("data-copy"));
      if (!codeEl) return;
      try {
        await navigator.clipboard.writeText(codeEl.textContent.trim());
        btn.textContent = extra[currentLang].btnCopied;
        setTimeout(() => {
          btn.textContent = strings[currentLang].btnCopy;
        }, 1600);
      } catch (_) {}
    });
  });

  document.querySelectorAll(".viewport-zoom").forEach((btn) => {
    btn.addEventListener("click", () => {
      const img = btn.querySelector("img");
      lightboxImg.src = img.src;
      lightboxImg.alt = img.alt;
      lightbox.hidden = false;
    });
  });

  lightboxClose.addEventListener("click", () => {
    lightbox.hidden = true;
  });

  lightbox.addEventListener("click", (e) => {
    if (e.target === lightbox) lightbox.hidden = true;
  });

  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape" && !lightbox.hidden) lightbox.hidden = true;
  });

  const preferred = (navigator.languages && navigator.languages[0]) || navigator.language || "en";
  applyLang(preferred.toLowerCase().startsWith("pt") ? "pt" : "en");
})();
