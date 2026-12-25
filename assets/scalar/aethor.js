// The Aethor brand on the Scalar API reference (the scalar viewer of aethor-docs-engine): at the top of the sidebar,
// the floating mark and the page's name (AethorBrand.mark(), from aethor-design-system's brand.js); at its foot,
// "Powered by Aethor · Scalar", where only "Aethor" and "Scalar" are links. Scalar renders the sidebar and may
// render it again, so both are put back whenever they are gone.
(function () {
  const brand = window.AethorBrand;
  if (!brand) return;

  // One line at the foot: our credit goes before Scalar's link, in the row of the light/dark toggle, and Scalar's
  // keeps its link with the name only.
  function credits() {
    const scalar = document.querySelector(".t-doc__sidebar .darklight-reference a:not(.aethor-credit-link)");
    if (!scalar) return;

    const line = scalar.parentElement;
    line.classList.add("aethor-credits");
    if (!line.querySelector(".aethor-credit")) line.insertBefore(brand.credit(), scalar);
    if (scalar.textContent.trim() !== "Scalar") {
      scalar.textContent = "Scalar";
      scalar.title = "Powered by Scalar";
    }
  }

  function place() {
    const sidebar = document.querySelector(".t-doc__sidebar");
    if (sidebar && !sidebar.querySelector(".aethor-brand")) sidebar.prepend(brand.mark());
    credits();
  }

  new MutationObserver(place).observe(document.body, { childList: true, subtree: true });
  place();
})();
