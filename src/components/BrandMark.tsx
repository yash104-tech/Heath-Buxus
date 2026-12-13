import React from "react";

interface BrandMarkProps {
  size?: number;
  className?: string;
}

export const BrandMark: React.FC<BrandMarkProps> = ({
  size = 36,
  className = "",
}) => {
  return (
    <img
      src="/assets/aistudio/Vitality_Heart_Wellness_Icon_6d872faa.png"
      alt="Health Buxus logo"
      width={size}
      height={size}
      referrerPolicy="no-referrer"
      style={{ width: size, height: size }}
      className={`shrink-0 rounded-[22%] object-cover shadow-xs bg-white ${className}`}
    />
  );
};
