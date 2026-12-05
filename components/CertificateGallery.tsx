"use client";

import { useEffect, useRef, useState } from "react";
import styles from "./CertificateGallery.module.css";

const photos = [
  { src: "/gift-cards/IMG_5045.webp", alt: "Подарункова картка RESET Clinic та чорна коробка" },
  { src: "/gift-cards/IMG_5046.webp", alt: "Сертифікат RESET Clinic у фірмовому пакуванні" },
  { src: "/gift-cards/IMG_5047.webp", alt: "Подарунковий комплект RESET Clinic з пакетом" },
  { src: "/gift-cards/IMG_5048.webp", alt: "Деталі подарункових карток RESET Clinic" },
];

export default function CertificateGallery() {
  const gallery = useRef<HTMLElement>(null);
  const track = useRef<HTMLDivElement>(null);
  const [index, setIndex] = useState(0);
  const [visible, setVisible] = useState(1);
  const [atEnd, setAtEnd] = useState(false);
  const [paused, setPaused] = useState(false);

  function moveTo(next: number) {
    const el = track.current;
    if (!el) return;
    const slides = el.children;
    const step = (slides[1] as HTMLElement).offsetLeft - (slides[0] as HTMLElement).offsetLeft;
    el.scrollTo({ left: Math.max(0, next) * step, behavior: matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth" });
  }

  useEffect(() => {
    const el = track.current;
    if (!el) return;
    function update() {
      if (!el) return;
      const first = el.children[0] as HTMLElement;
      const second = el.children[1] as HTMLElement;
      const step = second.offsetLeft - first.offsetLeft;
      if (!step) return;
      setIndex(Math.round(el.scrollLeft / step));
      setVisible(Math.max(1, Math.round((el.clientWidth + step - first.offsetWidth) / step)));
      setAtEnd(el.scrollLeft >= el.scrollWidth - el.clientWidth - 2);
    }
    const observer = new ResizeObserver(update);
    observer.observe(el);
    el.addEventListener("scroll", update, { passive: true });
    update();
    return () => {
      observer.disconnect();
      el.removeEventListener("scroll", update);
    };
  }, []);

  useEffect(() => {
    const el = track.current;
    if (!el || paused) return;

    const motion = window.matchMedia("(prefers-reduced-motion: reduce)");
    let lastInteraction = 0;
    let pointerDown = false;

    function interact() { lastInteraction = Date.now(); }
    function down() { pointerDown = true; interact(); }
    function up() { if (pointerDown) { pointerDown = false; interact(); } }

    function advance() {
      if (document.hidden || pointerDown || Date.now() - lastInteraction < 3000) return;
      const first = el!.children[0] as HTMLElement;
      const second = el!.children[1] as HTMLElement;
      if (!first || !second) return;
      const step = second.offsetLeft - first.offsetLeft;
      const max = el!.scrollWidth - el!.clientWidth;
      if (step <= 0 || max <= 2) return;
      const next = el!.scrollLeft >= max - 2
        ? 0
        : Math.min(max, (Math.round(el!.scrollLeft / step) + 1) * step);
      el!.scrollTo({ left: next, behavior: motion.matches ? "instant" : "smooth" });
    }

    const interval = window.setInterval(advance, 3000);
    const section = gallery.current;
    section?.addEventListener("pointerdown", down);
    section?.addEventListener("keydown", interact);
    el.addEventListener("wheel", interact, { passive: true });
    window.addEventListener("pointerup", up);
    window.addEventListener("pointercancel", up);
    window.addEventListener("blur", up);

    return () => {
      window.clearInterval(interval);
      section?.removeEventListener("pointerdown", down);
      section?.removeEventListener("keydown", interact);
      el.removeEventListener("wheel", interact);
      window.removeEventListener("pointerup", up);
      window.removeEventListener("pointercancel", up);
      window.removeEventListener("blur", up);
    };
  }, [paused]);

  return (
    <section ref={gallery} className={styles.gallery} aria-label="Фото подарункових сертифікатів" aria-roledescription="карусель">
      <div className={styles.track} ref={track} tabIndex={0} aria-label="Гортайте фотографії"
        onKeyDown={(event) => {
          if (event.key === "ArrowRight" || event.key === "ArrowLeft") {
            event.preventDefault();
            moveTo(index + (event.key === "ArrowRight" ? 1 : -1));
          }
        }}>
        {photos.map((photo, i) => (
          <div className={styles.slide} key={photo.src} role="group" aria-label={`${i + 1} з ${photos.length}`}>
            <img src={photo.src} alt={photo.alt} loading={i < 2 ? "eager" : "lazy"} decoding="async" draggable={false} />
          </div>
        ))}
      </div>
      <div className={styles.controls}>
        <span className={styles.count} aria-live={paused ? "polite" : "off"}>{String(index + 1).padStart(2, "0")}{visible > 1 ? "–" + String(Math.min(photos.length, index + visible)).padStart(2, "0") : ""} / 04</span>
        <div className={styles.dots}>
          {Array.from({ length: photos.length - visible + 1 }, (_, i) => (
            <button key={i} type="button" className={i === index ? styles.active : undefined} aria-label={`Перейти до фото ${i + 1}`} aria-current={i === index ? "true" : undefined} onClick={() => moveTo(i)} />
          ))}
        </div>
        <div className={styles.arrows}>
          <button type="button" aria-label={paused ? "Запустити автоперелистування" : "Призупинити автоперелистування"} onClick={() => setPaused(value => !value)}>{paused ? "▶" : "Ⅱ"}</button>
          <button type="button" aria-label="Попереднє фото" disabled={index === 0} onClick={() => moveTo(index - 1)}>←</button>
          <button type="button" aria-label="Наступне фото" disabled={atEnd} onClick={() => moveTo(index + 1)}>→</button>
        </div>
      </div>
    </section>
  );
}
