use context starter2024
import image as I
import reactors as R

# =========================
# Game constants
# =========================
WIDTH = 800
HEIGHT = 500
GROUND-H = 10          
GRAVITY = 0.5
JUMP = -10.0           
HORIZONTAL-SPEED = 5
PLATFORM-SPACING = 200
PLATFORM-WIDTH = 100
PLATFORM-HEIGHT = 10
PLATFORM-Y-MARGIN = 80  
SCROLL-SPEED = 3
FPS = 60


PLAYER-RADIUS = 15
PLAYER-WIDTH = PLAYER-RADIUS * 2
PLAYER-HEIGHT = PLAYER-RADIUS * 2
PLAYER-X = 200        


PLAYER-FALLBACK = I.circle(PLAYER-RADIUS, "solid", "blue")
PLATFORM-FALLBACK = I.rectangle(PLATFORM-WIDTH, PLATFORM-HEIGHT, "solid", "green")
LAVA-FALLBACK = I.rectangle(WIDTH, GROUND-H, "solid", "red")

PLAYER = PLAYER-FALLBACK
PLATFORM = PLATFORM-FALLBACK
LAVA = LAVA-FALLBACK

# =========================
# World state
# =========================
data Posn:
  | posn(x :: Number, y :: Number)
end

data World:
  | world(player-x :: Number, player-y :: Number, player-vy :: Number, platforms :: List<Posn>, score :: Number, game-over :: Boolean)
end

# =========================
# Init helpers
# =========================
fun init-platform(start-x):
  block:
    min-y = PLATFORM-Y-MARGIN
    max-y = HEIGHT - GROUND-H - 120
    if max-y <= min-y:
      posn(start-x, min-y)
    else:
      chosen = num-round(num-random(max-y - min-y) + min-y)
      posn(start-x,chosen)
  end
end 
    
end

fun init-world():
  world(PLAYER-X, HEIGHT / 2, 0,
        [list:
          init-platform(WIDTH),
          init-platform(WIDTH + PLATFORM-SPACING),
      init-platform(WIDTH + (2 * PLATFORM-SPACING))
        ],
        0, false)
end

INIT = init-world()

# =========================
# Small utilities
# =========================
fun rightmost-x(ps):
  cases (List) ps:
    | empty => 0
    | link(p, rest) => num-max(p.x, rightmost-x(rest))
  end
end

# =========================
# Platform collision check
# =========================



fun platform-top-if-landing(prev-y, new-y, new-vy, platforms):
  foldl(
    lam(acc, p):
      if acc.found:
        acc
      else:
        if
          ((p.x - (PLATFORM-WIDTH / 2)) < PLAYER-X) and
          ((p.x + (PLATFORM-WIDTH / 2)) > PLAYER-X) and
          ((prev-y + (PLAYER-HEIGHT / 2)) <= (p.y - 5)) and
          ((new-y + (PLAYER-HEIGHT / 2)) >= (p.y - 5)) and
          (new-vy >= 0)
        :
          { found: true, top-y: p.y - (PLAYER-HEIGHT / 2) }
        else:
          acc
        end
      end
    end,
    { found: false, top-y: new-y },
    platforms
  )
end


# =========================
# World update (tick)
# =========================
fun update(w :: World) -> World:
  if w.game-over:
    w
  else:

    nvy = w.player-vy + GRAVITY
    ny = w.player-y + nvy


    landing-info = platform-top-if-landing(w.player-y, ny, nvy, w.platforms)
    final-nvy = if landing-info.found: 0 else: nvy end
    final-ny  = if landing-info.found: landing-info.top-y else: ny end

    # Scroll platforms left
    moved = for map(p from w.platforms):
      posn(p.x - SCROLL-SPEED, p.y)
    end

    kept = for filter(p from moved):
      (p.x + (PLATFORM-WIDTH / 2)) > 0
    end

    block:
      rm = rightmost-x(kept)
      need = (length(kept) < 3) or (rm < (WIDTH + PLATFORM-SPACING))
      platforms1 =
        if need:
          link(init-platform(num-max(WIDTH, rm + PLATFORM-SPACING)), kept)
        else:
          kept
        end


      hit-lava = (final-ny + (PLAYER-HEIGHT / 2)) >= (HEIGHT - GROUND-H)
      over = hit-lava
      nscore = if landing-info.found: w.score + 1 else: w.score end
      clamped-x = num-max(PLAYER-WIDTH / 2,num-min(WIDTH - (PLAYER-WIDTH / 2), w.player-x))

      world(clamped-x, final-ny, final-nvy, platforms1, nscore, over)
    end
  end
end


# =========================
# Key handling
# =========================


fun on-key(w :: World, key :: String) -> World:
  if w.game-over and ((key == "r") or (key == "R")):
    INIT
  else if not(w.game-over):
    if (key == " ") or (key == "up") or (key == "w") or (key == "W"):
        world(w.player-x, w.player-y, JUMP, w.platforms, w.score, w.game-over)
    else if key == "a":
      nx = num-max(PLAYER-WIDTH / 2, w.player-x - HORIZONTAL-SPEED)
      world(nx, w.player-y, w.player-vy, w.platforms, w.score, w.game-over)
    else if key == "d":
      nx = num-min(WIDTH - (PLAYER-WIDTH / 2), w.player-x + HORIZONTAL-SPEED)
      world(nx, w.player-y, w.player-vy, w.platforms, w.score, w.game-over)
    else:
      w
    end
  else:
    w
  end
end

# =========================
# Drawing
# =========================
fun draw(w :: World) -> Image:
  sky = I.rectangle(WIDTH, HEIGHT, "solid", "skyblue")
  lava = I.rectangle(WIDTH, GROUND-H, "solid", "red")
  base = I.place-image(lava, WIDTH / 2, HEIGHT - (GROUND-H / 2), sky)

  # Draw platforms
  fun draw-all(ps, img):
    cases (List) ps:
      | empty => img
      | link(p, rest) => draw-all(rest, I.place-image(PLATFORM, p.x, p.y, img))
    end
  end
  scene = draw-all(w.platforms, base)

  # Draw player
  scene2 = I.place-image(PLAYER, w.player-x, w.player-y, scene)

  # HUD
  hud1 = I.place-image(I.text("Score: " + num-to-string(w.score), 20, "white"), 80, 30, scene2)
  hud2 = if w.game-over:
    I.place-image(I.text("Game Over - press R - To restart - Final Score = " + num-to-string(w.score)  , 26, "white"), WIDTH / 2, HEIGHT / 2, hud1)
  else:
    hud1
  end
  hud2
end

# =========================
# Run
# =========================
Floor_is_Lava =
  reactor:
    title : "Floor is Lava",
    init: INIT,
    on-tick: update,
    seconds-per-tick: 1 / FPS,
    on-key: on-key,
    to-draw: draw
  end

R.interact(Floor_is_Lava)
