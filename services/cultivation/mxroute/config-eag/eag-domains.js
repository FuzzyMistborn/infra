// Adds a dropdown to EAG's "Domain" field. Injected by nginx, as EAG has no setting for this.
(() => {
  const domains = [
    "{{ secret_personal_internal_url }}",
    "sl.{{ secret_personal_internal_url }}",
    "fuzzymistborn.com",
    "sl.fuzzymistborn.com",
  ];
  const OTHER = "__other__";

  // React tracks the input's value, so use the native setter and fire an event it listens for
  const setValue = (input, value) => {
    Object.getOwnPropertyDescriptor(window.HTMLInputElement.prototype, "value").set.call(input, value);
    input.dispatchEvent(new window.Event("input", { bubbles: true }));
  };

  const addDropdown = (input) => {
    const select = document.createElement("select");
    // Borrow the text box's styling; "auto" restores the native dropdown arrow
    select.className = input.className;
    select.style.appearance = "auto";
    select.setAttribute("aria-label", "Domain choices");

    const add = (value, text) => {
      const option = document.createElement("option");
      option.value = value;
      option.textContent = text;
      select.appendChild(option);
      return option;
    };
    add("", "Choose a domain").disabled = true;
    for (const domain of domains) add(domain, domain);
    add(OTHER, "Other…");

    const showInput = (show) => {
      input.style.display = show ? "" : "none";
      input.style.marginTop = show ? "8px" : "";
    };

    const current = input.value;
    select.value = !current || domains.includes(current) ? current : OTHER;
    showInput(select.value === OTHER);

    select.addEventListener("change", () => {
      const other = select.value === OTHER;
      showInput(other);
      setValue(input, other ? "" : select.value);
      if (other) input.focus();
    });

    input.parentNode.insertBefore(select, input);
    input.dataset.eagDropdown = "true";
  };

  // React renders the field after this script runs, so watch for it
  const attach = () => {
    for (const label of document.querySelectorAll("label")) {
      if (label.textContent.trim() !== "Domain") continue;
      const input = document.getElementById(label.htmlFor);
      if (input && !input.dataset.eagDropdown) addDropdown(input);
    }
  };
  new window.MutationObserver(attach).observe(document.body, { childList: true, subtree: true });
  attach();
})();
