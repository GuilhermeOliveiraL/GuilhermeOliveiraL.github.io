(function fitArticleFormulas(document, ResizeObserver, requestAnimationFrame) {
  const formulas = document.querySelectorAll(".article-formula");
  if (!formulas.length || !ResizeObserver) return;

  const observer = new ResizeObserver((entries) => {
    requestAnimationFrame(() => {
      entries.forEach(({ target }) => {
        const formula = target.firstElementChild;
        const availableWidth = Math.floor(target.getBoundingClientRect().width);

        formula.style.zoom = "";
        const naturalWidth = formula.getBoundingClientRect().width;

        if (availableWidth > 0 && naturalWidth > availableWidth) {
          formula.style.zoom = String(availableWidth / naturalWidth);
        }
      });
    });
  });

  formulas.forEach((formula) => observer.observe(formula));
})(document, window.ResizeObserver, requestAnimationFrame);
