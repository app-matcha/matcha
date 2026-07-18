import { useState } from "react";

type Faq = {
  q: string;
  a: string;
};

const FAQS: Faq[] = [
  {
    q: "When is Matcha launching?",
    a: "We're launching the beta in Lisbon this fall, with more cities right after. Waitlist members get in first.",
  },
  {
    q: "Will it be free?",
    a: "Yes, swiping, saving, and discovering are free forever. Optional perks come later.",
  },
  {
    q: "Is it available in my city?",
    a: "Join the waitlist and tell us where you eat. The most-requested cities launch next.",
  },
];

export const FaqSection = (): JSX.Element => {
  const [open, setOpen] = useState<Record<number, boolean>>({});

  return (
    <section id="faq" className="flex justify-center bg-[#F5F5F5]">
      <div className="flex flex-col gap-8 w-full max-w-[760px] px-6 py-[88px]">
        <h2
          className="m-0 font-poppins font-semibold tracking-[-0.02em] text-matcha-ink text-balance"
          style={{ fontSize: "clamp(28px,4vw,36px)" }}
        >
          Questions, answered.
        </h2>
        <div className="flex flex-col gap-3">
          {FAQS.map((item, i) => {
            const isOpen = !!open[i];
            return (
              <div
                key={item.q}
                className="flex flex-col rounded-xl bg-white overflow-hidden shadow-[0_2px_8px_rgba(0,0,0,0.04)]"
              >
                <button
                  type="button"
                  onClick={() => setOpen((o) => ({ ...o, [i]: !o[i] }))}
                  aria-expanded={isOpen}
                  className="flex items-center justify-between gap-3 min-h-[56px] px-5 bg-transparent font-semibold text-base text-matcha-ink cursor-pointer text-left"
                >
                  {item.q}
                  <span className="text-matcha-orange text-[22px] font-normal">
                    {isOpen ? "−" : "+"}
                  </span>
                </button>
                <div
                  className="grid transition-[grid-template-rows] duration-300 ease-[var(--ease-out-quint)]"
                  style={{ gridTemplateRows: isOpen ? "1fr" : "0fr" }}
                  aria-hidden={!isOpen}
                >
                  <div className="overflow-hidden">
                    <p className="m-0 px-5 pb-[18px] text-[15px] leading-[1.55] text-[#595959] text-pretty">
                      {item.a}
                    </p>
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
};
