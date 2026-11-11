# The welcome: a starter car and a first plate (2026-11-11)

The owner added two screen recordings and asked: "can you look at them as reffernce for what other
successful games are doing overall? i like a lot of the aspects of these games - some examples are
the 'chose your starter car' type stuff. for mine i want a couple things 1. chose starter car 2. a
license plate 'roll', a user selects what country plate they want for their first plate and then
its like an rng thing to get a plate ... it rolls ... anotehr is the store asthetic that these
games have - they look good".

## What the two games do

**DRIVE: Highway** (Cinnamon Cars; 86 s recorded).

- Loads on a tachometer whose needle is the progress, then PLAY.
- Opens in a garage with the car on show and three words: PLAY, CRATES, STORE.
- The car list names each car's rarity (COMMON, UNCOMMON); the car picked shows power, torque and
  weight with DRIVE and CUSTOMISE.
- Seconds after spawning, a "starter pack" offer with a countdown and "80% OFF" (a random rare car
  crate, cash, an hour of 2x cash, 99 R$).
- A seven-day login reward grid, day 7 a gold crate.
- The store: black and graphite with one neon green. A strip of outlined tabs (FEATURED, CARS,
  CRATES, CASH, BOOSTS, PASSES), the lit one filled. FEATURED is tiles of different sizes, each
  with a small filled label (ONE-TIME OFFER, BEST DEAL, TOP CAR), big rendered art that glows, and
  a white price button beside GIFT. Car cards carry a rarity label and rarity filter pills above.

**Driving Empire** (Voldex; 116 s recorded).

- First screen: "WELCOME TO DRIVING EMPIRE. Choose a starter vehicle to begin!" Three cars as
  cards (name, photo, Select) and a "Buy All Initial Cars" Robux button. The car picked then
  stands alone in a burst of yellow while the others shrink away, and a line says which it was.
- A big FREE claim button on a timer and the cash beside it, always on screen.
- The store: a saturated blue-to-purple panel. Text tabs with an underline (Featured, Cash, Car
  Packs, Gamepasses, Boosts). Tall cards that are mostly a photo of the car, the name large over
  it, a yellow price bar along the foot with a cyan gift button, and banners (NEW LIMITED!, 8 DAYS,
  MOST POPULAR, 25% MORE!).
- The garage: the car on a turntable, a row of icon tiles (paint, rims, plate, underglow ...),
  stat bars.

**In common:** the player owns a car within the first half minute, by choosing it. Stores lead
with one big thing and mix tile sizes. Every card has real art, a short filled label and a price
that reads as a button. One strong accent on a dark or saturated ground.

**Not taken from them** (ref/STORE_DESIGN.md, and the owner's own choices of 2026-11-11): a
purchase offer in the first minutes, a countdown on an offer made up for the player, paid random
crates, cash for Robux, paying to own every starter.

## What was built

1. **Choose your starter car.** Three sedans (`ShopConfig.starters`: Kamri, Sonatta, Akord), one
   free, picked with two taps; the picked car stands alone in a glow. The other two are bought
   like any car. *(Builder's calls: which three; 20,000 each for the unpicked; the car prices
   re-set for today's catalog.)*
2. **Roll your first plate.** Pick KSA, Dubai, Abu Dhabi or Kuwait; ROLL spins a reel of that
   country's plates and stops on the one the server rolled, which is registered to the player
   alone and fitted. Free, once. *(Builder's calls: 90% the cheapest tier, 10% the next; the
   shares are shown; no re-roll of any kind.)*
3. Then DRIVE: the player spawns in the starter with the plate on.

Server: `ShopAction "starter"` (`Economy.chooseStarter`), `PlateAction "roll"`
(`PlateService`), both once per profile, both kept through a stale save. Client:
`src/client/Welcome.luau`. Numbers: TUNING.md "Shop" and "Plates". Look: UI_SYSTEM.md "The welcome".

## The store's look

Not changed here. The owner offered a design proposal first ("you can use /design for any UI
proposals first"), and two wholesale restyles were rejected on 2026-11-10, so the store's next
look is proposed as mock-ups before any of it is built.

## Flagged for the owner

- The three starters and every car price are first guesses.
- The Arabic on the welcome (four short phrases) wants a native speaker's eye.
- Every Studio Play shows the welcome (a new in-memory profile each time): SKIP (STUDIO) is there.
