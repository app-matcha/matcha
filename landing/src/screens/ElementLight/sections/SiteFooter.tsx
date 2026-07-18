import matchaIcon from "../../../assets/matcha-icon.png";

export const SiteFooter = (): JSX.Element => {
  return (
    <footer className="flex justify-center bg-matcha-ink">
      <div className="flex flex-wrap items-center justify-between gap-4 w-full max-w-[1120px] px-6 py-14">
        <div className="flex items-center gap-2.5">
          <img
            src={matchaIcon}
            alt="Matcha app icon"
            width={32}
            height={32}
            loading="lazy"
            decoding="async"
            className="w-8 h-8 rounded-[9px]"
          />
          <span className="font-poppins font-bold text-[19px] text-white">
            Matcha<span className="text-matcha-orange">.</span>
          </span>
        </div>
        <span className="text-[13px] text-[#a3a3a3]">
          © 2026 Matcha. Swipe. Eat. Repeat.
        </span>
      </div>
    </footer>
  );
};
