type Testimonial = {
  quote: string;
  name: string;
  role: string;
  accent: string;
  rotate: string;
  marginTop: string;
};

const TESTIMONIALS: Testimonial[] = [
  {
    quote: "Never thought choosing dinner could feel so easy and fun.",
    name: "Lia M.",
    role: "Street Food Fan",
    accent: "#FF6B35",
    rotate: "-1deg",
    marginTop: "0px",
  },
  {
    quote: "Swipe, drool, decide. My new fave foodie ritual.",
    name: "André J.",
    role: "App Beta User",
    accent: "#2EC4B6",
    rotate: "1deg",
    marginTop: "16px",
  },
  {
    quote: "The AI picks always match my mood. Way better than lists.",
    name: "Sofia Q.",
    role: "Frequent Diner",
    accent: "#e0a72e",
    rotate: "-0.6deg",
    marginTop: "0px",
  },
];

export const TestimonialsSection = (): JSX.Element => {
  return (
    <section className="flex justify-center bg-white">
      <div className="flex flex-col gap-10 w-full max-w-[1120px] px-6 py-[88px]">
        <div className="flex flex-col gap-2">
          <span className="font-baloo font-semibold text-[15px] text-matcha-mint">
            Foodies approve
          </span>
          <h2
            className="m-0 font-poppins font-semibold tracking-[-0.02em] leading-[1.2] text-matcha-ink text-balance"
            style={{ fontSize: "clamp(28px,4vw,40px)" }}
          >
            Early testers share their cravings.
          </h2>
        </div>
        <div className="grid grid-cols-[repeat(auto-fit,minmax(280px,1fr))] gap-6 items-start">
          {TESTIMONIALS.map((t) => (
            <div
              key={t.name}
              className="flex flex-col gap-5 p-7 bg-[#F5F5F5] rounded-2xl"
              style={{ transform: `rotate(${t.rotate})`, marginTop: t.marginTop }}
            >
              <span
                className="font-baloo font-bold text-[32px] leading-[0]"
                style={{ color: t.accent }}
              >
                &ldquo;
              </span>
              <p className="m-0 text-base font-medium leading-[1.55] text-[#333333] text-pretty">
                {t.quote}
              </p>
              <div className="flex flex-col">
                <span className="text-sm font-semibold text-matcha-ink">
                  {t.name}
                </span>
                <span className="text-[13px] font-medium text-[#595959]">
                  {t.role}
                </span>
              </div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
};
