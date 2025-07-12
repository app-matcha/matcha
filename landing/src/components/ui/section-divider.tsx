import React from "react";
import { cn } from "../../lib/utils";

interface SectionDividerProps {
  className?: string;
  variant?: "default" | "light" | "bold";
}

export const SectionDivider: React.FC<SectionDividerProps> = ({
  className,
  variant = "default",
}) => {
  const variantClasses = {
    default: "h-px bg-gallery",
    light: "h-px bg-gallery/50",
    bold: "h-0.5 bg-silver-chalice",
  };

  return (
    <div
      className={cn(
        "w-full my-10",
        variantClasses[variant],
        className
      )}
    />
  );
};

export default SectionDivider;
