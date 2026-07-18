import matchaIcon from "../../../assets/matcha-icon.png";
import { scrollToId } from "../../../lib/scroll";

export const SiteHeader = (): JSX.Element => {
  return (
    <header className="sticky top-0 z-50 flex justify-center bg-white/90 backdrop-blur-md border-b border-[#F0F0F0]">
      <div className="flex items-center justify-between w-full max-w-[1120px] px-6 py-3.5">
        <div className="flex items-center gap-2.5">
          <img
            src={matchaIcon}
            alt="Matcha app icon"
            width={34}
            height={34}
            decoding="async"
            className="w-[34px] h-[34px] rounded-[10px]"
          />
          <span className="font-poppins font-bold text-xl tracking-[-0.02em] text-matcha-ink">
            Matcha<span className="text-matcha-orange">.</span>
          </span>
        </div>
        <nav className="flex items-center gap-6">
          <a
            href="#how-it-works"
            className="hidden sm:inline-flex sm:items-center py-2 text-sm font-medium text-[#999999] hover:text-matcha-orange transition-colors"
          >
            How it works
          </a>
          <a
            href="#faq"
            className="hidden sm:inline-flex sm:items-center py-2 text-sm font-medium text-[#999999] hover:text-matcha-orange transition-colors"
          >
            FAQ
          </a>
          <button
            type="button"
            onClick={() => scrollToId("join-beta")}
            className="h-11 px-5 rounded-full bg-matcha-orange text-white font-semibold text-sm cursor-pointer hover:bg-matcha-orange-dark active:scale-95 transition"
          >
            Join the waitlist
          </button>
        </nav>
      </div>
    </header>
  );
};
