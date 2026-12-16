const controls = document.querySelector("#controls");
const workload = document.querySelector("#workload");
const engine = document.querySelector("#jit");
const choiceBySuite = { hosted: "dasherize_path", standalone: "method_visibility" };
const panels = new Map(
  [...document.querySelectorAll(".workload")].map(panel => [panel.dataset.workload, panel])
);
const buttons = [...controls.querySelectorAll("button[data-suite]")];
const options = [...workload.options];

function selectWorkload(key, record = false) {
  const panel = panels.get(key);
  const suite = panel.dataset.suite;
  choiceBySuite[suite] = key;
  for (const button of buttons) {
    button.setAttribute("aria-pressed", String(button.dataset.suite === suite));
  }
  workload.replaceChildren(...options.filter(option => option.dataset.suite === suite));
  workload.value = key;
  document.querySelector("#jit-label").hidden = suite !== "hosted";
  for (const other of panels.values()) {
    other.open = other === panel;
    other.hidden = other !== panel;
  }
  for (const cohort of panel.querySelectorAll("[data-cohort]")) {
    cohort.hidden = cohort.dataset.cohort !== engine.value;
  }
  if (record) {
    const url = new URL(window.location.href);
    url.searchParams.set("workload", key);
    if (suite === "hosted" && engine.value === "yjit") url.searchParams.set("jit", "yjit");
    else url.searchParams.delete("jit");
    history.replaceState(null, "", url);
    document.querySelector("#chart-status").textContent =
      panel.querySelector("h3").textContent + ". " + panel.querySelector(".cohort:not([hidden]) .takeaway").textContent;
  }
}

const params = new URLSearchParams(location.search);
if (params.get("jit") === "yjit") engine.value = "yjit";
selectWorkload(panels.has(params.get("workload")) ? params.get("workload") : choiceBySuite.hosted);
document.querySelector("#explorer").classList.add("interactive");
controls.hidden = false;
for (const button of buttons) {
  button.addEventListener("click", () => selectWorkload(choiceBySuite[button.dataset.suite], true));
}
workload.addEventListener("change", () => selectWorkload(workload.value, true));
engine.addEventListener("change", () => selectWorkload(workload.value, true));

if (navigator.clipboard?.writeText) {
  const copy = document.querySelector("#copy");
  copy.hidden = false;
  let reset;
  copy.addEventListener("click", async () => {
    clearTimeout(reset);
    try {
      await navigator.clipboard.writeText(document.querySelector("#install-code").textContent);
      copy.textContent = "Copied";
    } catch {
      const range = document.createRange();
      range.selectNodeContents(document.querySelector("#install-code"));
      const selection = window.getSelection();
      selection.removeAllRanges();
      selection.addRange(range);
      copy.textContent = "Selected";
    }
    reset = setTimeout(() => { copy.textContent = "Copy"; }, 2200);
  });
}
