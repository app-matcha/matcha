import matchaIcon from "../../../assets/matcha-icon.png";

type FooterLink = { label: string; href: string };

const COLUMNS: { title: string; links: FooterLink[] }[] = [
  {
    title: "Product",
    links: [
      { label: "About", href: "#how-it-works" },
      { label: "Press", href: "#faq" },
      { label: "Contact", href: "#join-beta" },
    ],
  },
  {
    title: "Legal",
    links: [
      { label: "Terms", href: "#faq" },
      { label: "Privacy", href: "#faq" },
      { label: "Cookies", href: "#faq" },
    ],
  },
];

export const SiteFooter = (): JSX.Element => {
  return (
    <footer className="flex justify-center bg-matcha-ink">
      <div className="flex flex-wrap justify-between gap-10 w-full max-w-[1120px] px-6 py-14">
        <div className="flex flex-col gap-4">
          <div className="flex items-center gap-2.5">
            <img
              src={matchaIcon}
              alt="Matcha app icon"
              className="w-8 h-8 rounded-[9px]"
            />
            <span className="font-poppins font-bold text-[19px] text-white">
              Matcha<span className="text-matcha-orange">.</span>
            </span>
          </div>
          <span className="text-[13px] text-[#777777]">
            © 2026 Matcha. Swipe. Eat. Repeat.
          </span>
        </div>
        <div className="flex gap-16">
          {COLUMNS.map((col) => (
            <div key={col.title} className="flex flex-col gap-2.5">
              <span className="text-sm font-semibold text-white">
                {col.title}
              </span>
              {col.links.map((link) => (
                <a
                  key={link.label}
                  href={link.href}
                  className="text-sm font-medium text-[#999999] hover:text-matcha-orange transition-colors"
                >
                  {link.label}
                </a>
              ))}
            </div>
          ))}
        </div>
      </div>
    </footer>
  );
};
