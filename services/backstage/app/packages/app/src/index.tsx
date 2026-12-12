import "@backstage/cli/asset-types";
import ReactDOM from "react-dom/client";
import App from "./App";
import "@backstage/ui/css/styles.css";

const root = document.getElementById("root");
if (!root) throw new Error("no element with id root in the page");
ReactDOM.createRoot(root).render(App.createRoot());
