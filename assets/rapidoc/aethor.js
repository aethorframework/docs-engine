// The Aethor brand on RapiDoc (the rapidoc viewer of aethor-docs-engine): the floating mark and the page's name in
// the `nav-logo` slot, above the version selector when there is one; "Powered by Aethor · RapiDoc" in the `footer`
// slot; and the brand's colors in the system's light or dark mode. The slots are light DOM, so brand.css styles
// what goes in them.
(function () {
  const brand = window.AethorBrand;
  const doc = document.querySelector("rapi-doc");
  if (!brand || !doc) return;

  // Both palettes come from aethor-design-system's colors: the dark one as the page's attributes, the light one in
  // data-aethor-light.
  const LIGHT = JSON.parse(doc.dataset.aethorLight || "{}");
  const dark = Object.fromEntries(Object.keys(LIGHT).map((name) => [name, doc.getAttribute(name)]));

  function paint(light) {
    const colors = light ? LIGHT : dark;
    Object.entries(colors).forEach(([name, value]) => doc.setAttribute(name, value));
    document.body.classList.toggle("light-mode", light);
    document.body.classList.toggle("dark-mode", !light);
  }

  const nav = doc.querySelector(".aethor-nav");
  if (nav) nav.prepend(brand.mark());

  const select = doc.querySelector(".aethor-versions");
  if (select) select.addEventListener("change", () => doc.setAttribute("spec-url", select.value));

  const footer = doc.querySelector(".aethor-footer");
  if (footer) {
    const viewer = document.createElement("a");
    viewer.href = "https://rapidocweb.com/";
    viewer.target = "_blank";
    viewer.rel = "noopener";
    viewer.title = "Powered by RapiDoc";
    viewer.textContent = "RapiDoc";
    footer.append(brand.credit(), viewer);
  }

  const query = window.matchMedia("(prefers-color-scheme: light)");
  paint(query.matches);
  query.addEventListener("change", (event) => paint(event.matches));
})();
