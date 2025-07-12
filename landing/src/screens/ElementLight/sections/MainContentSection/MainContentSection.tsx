import {
  Accordion,
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
} from "../../../../components/ui/accordion";

export const MainContentSection = (): JSX.Element => {
  // FAQ data for mapping
  const faqItems = [
    { question: "When is BiteSwipe launching?" },
    { question: "Will it be free?" },
    { question: "Is it available in my city?" },
  ];

  return (
    <section id="faq" className="flex flex-col w-full max-w-[390px] items-start py-10 relative">
      <div className="w-full">
        <Accordion type="single" collapsible className="w-full">
          {faqItems.map((item, index) => (
            <AccordionItem
              key={`faq-${index}`}
              value={`item-${index + 1}`}
              className="border-none mb-3"
            >
              <AccordionTrigger className="flex h-10 items-center py-0 px-4 rounded-[10px] bg-gallery hover:bg-gallery hover:no-underline data-[state=open]:rounded-b-none transition-none">
                <span className="font-inter-variable-medium text-[15px] text-black tracking-[-0.15px] leading-[15px]">
                  {item.question}
                </span>
              </AccordionTrigger>
              <AccordionContent className="pt-0 pb-1 px-[52px] bg-gallery rounded-b-[10px] transition-none">
                {/* Content would go here - placeholder based on the FAQ structure */}
                <p className="text-sm text-boulder font-medium">
                  This information will be available soon.
                </p>
              </AccordionContent>
            </AccordionItem>
          ))}
        </Accordion>
      </div>
    </section>
  );
};
