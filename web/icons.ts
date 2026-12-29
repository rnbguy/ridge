import system from "@carbon/icons/svg/32/laptop.svg"
import code from "@carbon/icons/svg/32/code.svg"
import sync from "@carbon/icons/svg/32/renew.svg"
import sun from "@carbon/icons/svg/32/awake.svg"
import moon from "@carbon/icons/svg/32/moon.svg"
import expand from "@carbon/icons/svg/32/maximize.svg"
import shrink from "@carbon/icons/svg/32/minimize.svg"
import play from "@carbon/icons/svg/32/play--filled.svg"
import stop from "@carbon/icons/svg/32/stop--filled.svg"
import pulse from "@carbon/icons/svg/32/activity.svg"
import download from "@carbon/icons/svg/32/download.svg"
import copy from "@carbon/icons/svg/32/copy.svg"
import info from "@carbon/icons/svg/32/information--filled.svg"
import chevron from "@carbon/icons/svg/32/chevron--down.svg"
import alert from "@carbon/icons/svg/32/warning--alt.svg"
import error from "@carbon/icons/svg/32/close--filled.svg"
import success from "@carbon/icons/svg/32/checkmark--filled.svg"
import check from "@carbon/icons/svg/32/checkmark.svg"
import clock from "@carbon/icons/svg/32/time.svg"
import link from "@carbon/icons/svg/32/share.svg"
const icons: Record<string, string> = {
  link,
  "device-desktop": system,
  "file-code": code,
  sync,
  sun,
  moon,
  "screen-full": expand,
  "screen-normal": shrink,
  play,
  "square-fill": stop,
  pulse,
  download,
  copy,
  info,
  "chevron-down": chevron,
  alert,
  "x-circle": error,
  "check-circle": success,
  check,
  clock,
}
export function icon(name: string): SVGElement {
  const svg = new DOMParser().parseFromString(
    icons[name],
    "image/svg+xml",
  ).documentElement
  if (!(svg instanceof SVGElement)) throw new Error("Missing icon " + name)
  svg.setAttribute("fill", "currentColor")
  svg.setAttribute("width", "16")
  svg.setAttribute("height", "16")
  svg.setAttribute("aria-hidden", "true")
  return svg
}
