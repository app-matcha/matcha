import { useState } from "react";

export const WaitlistSection = (): JSX.Element => {
  const [joined, setJoined] = useState(false);

  return (
    <section id="join-beta" className="flex justify-center bg-white px-6 pb-[88px]">
      <div
        className="flex flex-wrap items-center gap-8 w-full max-w-[1120px] px-12 py-14 rounded-3xl shadow-[0_20px_48px_rgba(255,107,53,0.35)]"
        style={{ background: "linear-gradient(120deg,#FF6B35,#ff8b5c)" }}
      >
        <div className="flex flex-col gap-2.5 flex-[1_1_360px]">
          <h2
            className="m-0 font-poppins font-semibold tracking-[-0.02em] leading-[1.2] text-white"
            style={{ fontSize: "clamp(26px,3.5vw,36px)" }}
          >
            Get early access.
          </h2>
          <p className="m-0 text-[17px] font-medium text-white/85">
            Bite sooner. No spam, just the launch invite.
          </p>
        </div>
        <form
          className="flex flex-wrap gap-2.5 flex-[1_1_340px]"
          onSubmit={(e) => {
            e.preventDefault();
            setJoined(true);
          }}
        >
          <input
            type="email"
            required
            placeholder="name@matcha.com"
            aria-label="Email address"
            className="flex-[1_1_200px] h-12 px-4 rounded-xl border-none bg-white text-base text-[#333333] outline-none focus:shadow-[0_0_0_3px_rgba(46,196,182,0.6)]"
          />
          <button
            type="submit"
            className="h-12 px-6 rounded-xl bg-matcha-ink text-white font-semibold text-sm cursor-pointer whitespace-nowrap hover:bg-[#333333] transition-colors"
          >
            {joined ? "Great taste! 🎉" : "Join the waitlist"}
          </button>
        </form>
      </div>
    </section>
  );
};
