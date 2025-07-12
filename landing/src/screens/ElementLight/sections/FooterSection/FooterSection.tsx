export const FooterSection = (): JSX.Element => {
  // Product links data
  const productLinks = [
    { title: "Product", isHeading: true },
    { title: "About", isHeading: false },
    { title: "Press", isHeading: false },
    { title: "Contact", isHeading: false },
  ];

  // Legal links data
  const legalLinks = [
    { title: "Legal", isHeading: true },
    { title: "Terms", isHeading: false },
    { title: "Privacy", isHeading: false },
    { title: "Cookies", isHeading: false },
  ];

  return (
    <footer className="flex flex-col w-full items-start gap-10 py-[50px] relative">
      <div className="flex items-center gap-2">
        <img
          className="w-6 h-6"
          alt="Logo"
          src="data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYnKSopGR8tMC0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCj/wAARCAABAAEDASIAAhEBAxEB/8QAFQABAQAAAAAAAAAAAAAAAAAAAAv/xAAUEAEAAAAAAAAAAAAAAAAAAAAA/8QAFQEBAQAAAAAAAAAAAAAAAAAAAAX/xAAUEQEAAAAAAAAAAAAAAAAAAAAA/9oADAMBAAIRAxEAPwCdABmX/9k="
        />
        <span className="font-inter-bold text-black text-lg">
          BiteSwipe®
        </span>
      </div>

      <div className="flex flex-col items-start gap-2.5">
        {productLinks.map((link, index) => (
          <div key={`product-${index}`} className="flex flex-col items-start">
            <div className="flex flex-col items-center w-full">
              <div
                className={`w-fit mt-[-1.00px] font-inter-variable-medium  ${
                  link.isHeading
                    ? "text-black"
                    : "text-dusty-gray"
                }  text-center   whitespace-nowrap `}
              >
                {link.title}
              </div>
            </div>
          </div>
        ))}
      </div>

      <div className="flex flex-col items-start gap-2.5">
        {legalLinks.map((link, index) => (
          <div key={`legal-${index}`} className="flex flex-col items-start">
            <div className="flex flex-col items-center w-full">
              <div
                className={`w-fit mt-[-1.00px] font-inter-variable-medium  ${
                  link.isHeading
                    ? "text-black"
                    : "text-dusty-gray"
                }  text-center   whitespace-nowrap `}
              >
                {link.title}
              </div>
            </div>
          </div>
        ))}
      </div>
    </footer>
  );
};
