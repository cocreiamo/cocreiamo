/** i18n strings for cocreiamo.com. English-first: EN at root, IT under /it/.
    The footer template reads i18n[page.lang]; nothing is duplicated in markup. */
const corporate =
    "Cocreiamo di Bilotta Francesco · P. IVA IT03088910355 · REA RE362121";

const socials = [
    { name: "YouTube", url: "https://youtube.com/@cocreiamotechnologies" },
    { name: "X", url: "https://x.com/cocreiamo" },
    {
        name: "LinkedIn",
        url: "https://linkedin.com/company/cocreiamo-technologies",
    },
    { name: "GitHub", url: "https://github.com/cocreiamo" },
];

interface Link {
    name: string;
    url: string;
}

interface Language {
    home: string;
    legalHead: string;
    legals: Link[];
    corporate: string;
    tagline: string;
}

const i18n: { socials: Link[]; en: Language; it: Language } = {
    socials,
    en: {
        home: "/",
        legalHead: "Legal",
        legals: [
            { name: "Legal notice", url: "/legal-notice/" },
            { name: "Privacy notice", url: "/privacy-notice/" },
            { name: "Privacy policy", url: "/privacy-policy/" },
            { name: "Cookie policy", url: "/cookie-policy/" },
            { name: "Cookie preferences", url: "/cookie-preferences/" },
            { name: "Whistleblowing", url: "/whistleblowing/" },
            { name: "Security policy", url: "/security-policy/" },
        ],
        corporate: corporate,
        tagline: "Pursuit of a Christian entrepreneurship",
    },
    it: {
        home: "/it/",
        legalHead: "Legal",
        legals: [
            { name: "Note legali", url: "/it/note-legali/" },
            { name: "Informativa privacy", url: "/it/informativa-privacy/" },
            { name: "Privacy policy", url: "/it/privacy-policy/" },
            { name: "Cookie policy", url: "/it/cookie-policy/" },
            { name: "Preferenze Cookie", url: "/it/preferenze-cookie/" },
            { name: "Whistleblowing", url: "/it/whistleblowing/" },
            { name: "Security policy", url: "/it/security-policy/" },
        ],
        corporate: corporate,
        tagline: "Alla ricerca di un'imprenditoria cristiana",
    },
};

export default i18n;
