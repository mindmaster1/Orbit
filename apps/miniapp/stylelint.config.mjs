/** @type {import('stylelint').Config} */
export default {
  extends: "stylelint-config-standard",
  rules: {
    "unit-no-unknown": [true, { ignoreUnits: ["rpx"] }],
    "selector-type-no-unknown": [
      true,
      { ignoreTypes: ["page", "view", "text", "button", "image", "scroll-view", "swiper", "input", "textarea", "navigator"] },
    ],
    "selector-class-pattern": null,
  },
};
