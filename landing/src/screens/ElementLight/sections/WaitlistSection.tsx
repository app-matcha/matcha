import { useState, type FormEvent } from "react";

// Web3Forms access key — public by design (client-side, routes submissions to
// the form owner's inbox). Safe to ship in the bundle.
const WEB3FORMS_ACCESS_KEY = "53366392-20a7-488c-86dc-5175419f0ca6";

type Status = "idle" | "loading" | "success" | "error";

export const WaitlistSection = (): JSX.Element => {
  const [status, setStatus] = useState<Status>("idle");

  const onSubmit = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setStatus("loading");
    const form = event.currentTarget;
    try {
      const response = await fetch("https://api.web3forms.com/submit", {
        method: "POST",
        body: new FormData(form),
      });
      const data = await response.json();
      if (data.success) {
        setStatus("success");
        form.reset();
      } else {
        setStatus("error");
      }
    } catch {
      setStatus("error");
    }
  };

  return (
    <section id="join-beta" className="flex justify-center bg-white px-6 pb-[88px]">
      <div
        className="flex flex-wrap items-center gap-8 w-full max-w-[1120px] px-12 py-14 rounded-3xl shadow-[0_20px_48px_rgba(255,107,53,0.35)]"
        style={{ background: "linear-gradient(120deg,#FF6B35,#ff8b5c)" }}
      >
        <div className="flex flex-col gap-2.5 flex-[1_1_360px]">
          <h2
            className="m-0 font-poppins font-semibold tracking-[-0.02em] leading-[1.2] text-white text-balance"
            style={{ fontSize: "clamp(26px,3.5vw,36px)" }}
          >
            Get early access.
          </h2>
          <p className="m-0 text-[17px] font-medium text-white/85 text-pretty">
            Bite sooner. No spam, just the launch invite.
          </p>
        </div>

        {status === "success" ? (
          <div className="flex-[1_1_340px]" role="status" aria-live="polite">
            <p className="m-0 font-poppins font-semibold text-xl text-white">
              Great taste! 🎉
            </p>
            <p className="m-0 mt-1 text-[15px] font-medium text-white/85">
              You're on the list — we'll email you the moment Matcha opens.
            </p>
          </div>
        ) : (
          <form
            className="flex flex-wrap gap-2.5 flex-[1_1_340px]"
            onSubmit={onSubmit}
          >
            <input type="hidden" name="access_key" value={WEB3FORMS_ACCESS_KEY} />
            <input type="hidden" name="subject" value="New Matcha waitlist signup" />
            <input type="hidden" name="from_name" value="Matcha waitlist" />
            {/* Honeypot: real users leave this empty; bots trip it. */}
            <input
              type="checkbox"
              name="botcheck"
              tabIndex={-1}
              autoComplete="off"
              aria-hidden="true"
              className="hidden"
              style={{ display: "none" }}
            />

            <input
              type="email"
              name="email"
              required
              disabled={status === "loading"}
              placeholder="name@matcha.com"
              aria-label="Email address"
              className="flex-[1_1_200px] h-12 px-4 rounded-xl border-none bg-white text-base text-[#333333] outline-none focus:shadow-[0_0_0_3px_rgba(46,196,182,0.6)] disabled:opacity-70"
            />
            <button
              type="submit"
              disabled={status === "loading"}
              className="h-12 px-6 rounded-xl bg-matcha-ink text-white font-semibold text-sm cursor-pointer whitespace-nowrap hover:bg-[#333333] active:scale-95 transition disabled:opacity-70 disabled:cursor-default"
            >
              {status === "loading"
                ? "Joining…"
                : status === "error"
                  ? "Try again"
                  : "Join the waitlist"}
            </button>

            {status === "error" && (
              <p
                className="basis-full m-0 text-[13px] font-medium text-white"
                role="alert"
              >
                Something went wrong — please try again.
              </p>
            )}
          </form>
        )}
      </div>
    </section>
  );
};
