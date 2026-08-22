# frozen_string_literal: true

require "jekyll"

module Jekyll
  BEFORE_AFTER_ATTR_RE = /(\w+)\s*=\s*(?:"([^"]*)"|'([^']*)'|(\S+))/

  def self.parse_ba_attrs(markup)
    attrs = {}
    markup.scan(BEFORE_AFTER_ATTR_RE) do |key, double, single, bare|
      attrs[key] = double || single || bare
    end
    attrs
  end

  # Dedup script: only emit the JS block once per page
  BEFORE_AFTER_SCRIPT_FLAG = :before_after_script_emitted

  class BeforeAfterTag < Liquid::Tag
    def initialize(tag_name, markup, tokens)
      super
      @attributes = Jekyll.parse_ba_attrs(markup)
    end

    def render(context)
      config   = context.registers[:site]&.config&.dig("before_after") || {}
      before   = @attributes["before"]   || ""
      after    = @attributes["after"]    || ""
      b_label  = @attributes["before_label"] || config["before_label"] || "Before"
      a_label  = @attributes["after_label"]  || config["after_label"]  || "After"
      start    = (@attributes["start"]   || config["start"]   || 50).to_i
      orient   = @attributes["orientation"] || config["orientation"] || "horizontal"
      alt_b    = @attributes["alt_before"] || ""
      alt_a    = @attributes["alt_after"]  || ""
      srcset_b = @attributes["srcset_before"] || ""
      srcset_a = @attributes["srcset_after"]  || ""
      sizes    = @attributes["sizes"] || "(max-width: 768px) 100vw, 100vw"

      before_img = build_img(before, alt_b, srcset_b, sizes)
      after_img  = build_img(after,  alt_a, srcset_a, sizes)

      script_block = emit_script(context)

      <<~HTML
        <div class="before-after" data-orientation="#{orient}" data-start="#{start}">
          <div class="before-after__before">
            #{before_img}
            #{b_label.empty? ? "" : %(<span class="before-after__label before-after__label--before">#{b_label}</span>)}
          </div>
          <div class="before-after__after">
            #{after_img}
            #{a_label.empty? ? "" : %(<span class="before-after__label before-after__label--after">#{a_label}</span>)}
          </div>
          <div class="before-after__handle"
               role="slider"
               aria-label="Image comparison slider"
               aria-valuenow="#{start}"
               aria-valuemin="0"
               aria-valuemax="100"
               tabindex="0">
            <div class="before-after__handle-line"></div>
            <div class="before-after__handle-knob">
              <svg viewBox="0 0 24 24" aria-hidden="true" focusable="false">
                <path d="M8 5l-5 7 5 7M16 5l5 7-5 7" stroke="currentColor" stroke-width="2"
                      stroke-linecap="round" stroke-linejoin="round" fill="none"/>
              </svg>
            </div>
          </div>
        </div>
        #{script_block}
      HTML
    end

    private

    def build_img(src, alt, srcset, sizes)
      if srcset && !srcset.empty?
        %(<picture><source srcset="#{srcset}" sizes="#{sizes}"><img src="#{src}" alt="#{alt}" loading="lazy" draggable="false"></picture>)
      else
        %(<img src="#{src}" alt="#{alt}" loading="lazy" draggable="false">)
      end
    end

    def emit_script(context)
      return "" if context.registers[BEFORE_AFTER_SCRIPT_FLAG]
      context.registers[BEFORE_AFTER_SCRIPT_FLAG] = true
      <<~JS
        <script>
        (function() {
          function initSlider(el) {
            var orientation = el.dataset.orientation === "vertical" ? "vertical" : "horizontal";
            var handle = el.querySelector(".before-after__handle");
            var beforePane = el.querySelector(".before-after__before");
            var start = parseFloat(el.dataset.start) || 50;
            var dragging = false;

            function setPosition(pct) {
              pct = Math.min(100, Math.max(0, pct));
              if (orientation === "vertical") {
                beforePane.style.clipPath = "inset(0 0 " + (100 - pct) + "% 0)";
                handle.style.top = pct + "%";
                handle.style.left = "";
              } else {
                beforePane.style.clipPath = "inset(0 " + (100 - pct) + "% 0 0)";
                handle.style.left = pct + "%";
                handle.style.top = "";
              }
              handle.setAttribute("aria-valuenow", Math.round(pct));
            }

            function pctFromEvent(e) {
              var rect = el.getBoundingClientRect();
              if (orientation === "vertical") {
                return ((e.clientY - rect.top) / rect.height) * 100;
              } else {
                return ((e.clientX - rect.left) / rect.width) * 100;
              }
            }

            handle.addEventListener("pointerdown", function(e) {
              dragging = true;
              handle.setPointerCapture(e.pointerId);
              el.classList.add("before-after--dragging");
              e.preventDefault();
            });

            handle.addEventListener("pointermove", function(e) {
              if (!dragging) return;
              setPosition(pctFromEvent(e));
            });

            handle.addEventListener("pointerup", function() {
              dragging = false;
              el.classList.remove("before-after--dragging");
            });

            handle.addEventListener("pointercancel", function() {
              dragging = false;
              el.classList.remove("before-after--dragging");
            });

            // Keyboard support
            handle.addEventListener("keydown", function(e) {
              var step = e.shiftKey ? 1 : 5;
              var cur = parseFloat(handle.getAttribute("aria-valuenow")) || 50;
              if (e.key === "ArrowRight" || e.key === "ArrowDown") {
                setPosition(cur + step);
                e.preventDefault();
              } else if (e.key === "ArrowLeft" || e.key === "ArrowUp") {
                setPosition(cur - step);
                e.preventDefault();
              }
            });

            // Click anywhere on container to jump
            el.addEventListener("pointerdown", function(e) {
              if (e.target === handle || handle.contains(e.target)) return;
              setPosition(pctFromEvent(e));
            });

            // Recalculate on resize
            if (window.ResizeObserver) {
              new ResizeObserver(function() {
                var cur = parseFloat(handle.getAttribute("aria-valuenow")) || start;
                setPosition(cur);
              }).observe(el);
            }

            setPosition(start);
          }

          function init() {
            document.querySelectorAll(".before-after").forEach(function(el) {
              if (!el.dataset.baInit) {
                el.dataset.baInit = "1";
                initSlider(el);
              }
            });
          }

          if (document.readyState === "loading") {
            document.addEventListener("DOMContentLoaded", init);
          } else {
            init();
          }
        })();
        </script>
      JS
    end
  end
end

Liquid::Template.register_tag("before_after", Jekyll::BeforeAfterTag)
