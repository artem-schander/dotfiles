local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node

return {
    s("vdd", { t("var_dump("), i(1), t("); die;") }),
    s({ trig = "pfunc", name = "Public Function" }, {
        t({"/**"}),
        t({"", " * "}), i(1, "describe what your function does"),
        t({"", " *"}),
        t({"", " * @return "}), i(2, "void"),
        t({"", " */"}),
        t({"", "public function "}), i(3, "doSomething"), t({"("}), i(4), t({")"}),
        t({"", "{"}),
        t({"", "    "}), i(0, "//"),
        t({"", "}"}),
    }),
    s({ trig = "printr", name = "Print Inside Pre Tags" }, {
        t({"echo '<pre>';"}),
        t({"", "print_r("}), i(1), t({");"}),
        t({"", "echo '</pre>';", ""}),
        i(0, "die;"),
    }),
}
