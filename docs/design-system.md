# The garden at night: the design kit of the AURA shopping app

A perfume counter in the evening. The page is a dark room (by day a pale one) with one lamp in the ceiling; what matters is lit, what waits is not. Everything a screen needs is in two folders:

- `lib/theme/experience/`: light, shapes, movement, touch. Nothing here knows about the shop.
- `lib/common/page/` and `lib/common/basewidget/`: the parts a page is built from.

`test/theme_v2/the_kit_is_described_test.dart` fails when a part of these folders is not named on this page.

Which screens are already composed from it, and which still wait, is written in the [register](design-register/README.md). Whoever composes a screen says so there with `dart run tool/design_register.dart composed`.

## 1. How a screen is made

Before any part is chosen, answer three questions: what is the one thing a person comes here for, what of AURA's own world shows it (road, shelf, bottle, niche, ribbon, stamp, ticket, receipt), and how does everything else step back so that it leads? A page that keeps its old order and only wears new parts is not done.

```dart
AuraPage(
  title: getTranslated('my_coupons', context)!,
  onRefresh: controller.reload,
  slivers: [
    SliverToBoxAdapter(child: TheOneThing()),          // the lamp card, or a stage
    const SliverToBoxAdapter(child: AuraHeading('…')),
    AuraProductList(products: controller.products),  // null: still on their way
  ],
  bottom: AuraActionBar(child: CustomButton(…)),     // what the page is for, under the thumb
);
```

Limits that keep the room quiet: one **solid lit card** to a screen (`PaneKind.lamp`), two lamps in all, one to three corners cut out for a button (`notch`), never a row of equal cards where one of them matters more, never the same entrance on every part.

## 2. The theme has the say

Who the shop is stands in one place, `brand/brand.json`: its names, its colours, its two families of letters and its logo with the least width its guide allows. `php scripts/brand/apply.php` writes from it the colours of `lib/theme/experience/` and `lib/theme/aura_identity.dart`; with `--check` it only says whether they agree. No page names a colour, a family of letters or a file of the logo: `AuraBrand` puts the logo, the small sign or the name in words into the room it is given, whichever of them the guide allows there.

Every colour, letter, corner and time is asked of the look, never written into a widget:

```dart
final look = AuraLook.of(context);
look.palette.text            // the fifteen colours of the theme
look.garden.sandText         // the light: what a theme has no name for
look.night                   // the same look after dark, for whatever lies on a stage
look.cardCorners             // 28 stage and sheet, 24/20 pane, 16 photograph
look.figure(34)              // thin and large, for a figure
```

A colour a merchant chose is carried into the garden's light and brought towards the ink until it can be read. What a merchant left alone looks as the garden has it (`GardenPalette`). `components` of the look decide the kind of product card, category, button, sign, loading state and header; a new part honours them too.

| Token of `look.garden` | Day | Night | For |
|---|---|---|---|
| `ground` | pale | dark | the page, drawn by `AuraGround` |
| `lightAbove`, `lightBelow` | sand, leaf | sand, leaf | the two fields of light on it |
| `pane`, `paneOver` | white glass | dark glass | a pane; one that lies over others |
| `edgeLit`, `edge` | white | sand, leaf | upper edge under the lamp; further down |
| `line`, `strongLine`, `fill`, `strongFill` | | | separations and quiet grounds |
| `sand`, `sandBright`, `sandText` | the warm light of the shop | the same, brighter | marks; hearts; words in sand |
| `leaf`, `leafBright` | the living colour of the shop | the same, brighter | how a stage is lit and what grows on it; it says nothing |
| `good`, `goodBright`, `goodFill` | green in every shop | the same, brighter | arrived, saved, in the bag |
| `back`, `backFill` | rose in every shop | the same, brighter | **went back, failed or was called off, and nothing else** |
| `warningFill` | | | the ground of a warning |
| `lamp`, `lampInk`, `lampGlow` | the first colour of the shop | sand | the button that leads, the chosen place of the bar |
| `lampCard`, `lampCardInk` | sand | sand | the one lamp card of a screen |
| `before`, `rest` | | | the period before; everything that is not chosen |
| `heat`, `chart` | | | six steps from nothing to the most; kinds side by side |

Contrast: words 4.5 to 1, marks 3 to 1, held by `palette_contrast_test`.

**Letters.** Words are heavy and small (700 to 800), figures thin and large (the Latin letters of the shop at 250 to 300, `look.figure`). Nothing that is read is under 14, a label not under 13, an axis not under 12. Three sizes to a part at most. No capitals for a label, no "A · B · C".

**Room.** 16 or 18 at the side of a page, twice as much between groups as inside one. A pane has 18 inside.

## 3. Shapes

| Part | For | Example |
|---|---|---|
| `PaneOutline` | what any of the outlines below is | `outline.pathOf(rect, direction)` |
| `RoundOutline` | a pane, a pill | `RoundOutline.all(24)` |
| `NicheOutline` | the arch: whatever is counted or sold | `const NicheOutline()` |
| `NotchOutline` | a corner cut out for a round button | made by `AuraPane(notch: …)` |
| `TicketOutline` | a coupon, a receipt with a tear | made by `AuraTicket` |
| `ReceiptOutline` | paper torn off a roll: a foot of small bites | made by `AuraReceipt` |
| `PocketOutline` | the front of a purse, with a dip for the thumb | made by the wallet |
| `RibbonOutline` | words that run past | `const RibbonOutline()` |
| `ScreenOutline` | a night that fills the whole screen and shows no edge | `AuraStage(outline: const ScreenOutline(), …)` |
| `SheetOutline` | a sheet from the foot of the screen, with no edge at its own foot | made by `AuraSheet` |
| `TagOutline` | a paper tag with its hole, for a price that was marked down | made by `AuraPriceTag` |

`PaneDecoration.of(look, kind:, outline:)` is the same surface for a `Container` or an `AnimatedContainer`. `OutlineClipper` cuts a child to an outline.

## 4. Surfaces and light

| Part | For | Example |
|---|---|---|
| `AuraGround` | the ground of a page; `AuraPage` has it already | `AuraGround(child: …)` |
| `AuraGroundPatch` | the ground behind something pinned, with a soft edge | `AuraGroundPatch(strength: 1)` |
| `AuraSafeGround` | stands once around the whole app: pages end above the phone's own bar and the ground goes on beneath it | `AuraSafeGround(child: …)` |
| `AuraOpenPages` | watches the navigator of the app, so that the dimming behind a sheet or a question reaches the edge of the glass as well | `GoRouter(observers: [AuraOpenPages()])` |
| `AuraToTheEdge` | what stands on the foot of the screen in a colour of its own, a sheet or a dark page: the strip under the phone's own bar wears that colour too, as long as it is on top. `AuraSheet` has it already | `AuraToTheEdge(color: surface, child: …)` |
| `AuraPane` | a surface. `kind:` `pane` glass, `solid` over others, `inset` pressed in, `stage` dark by day too, `lamp` the lit card | `AuraPane(isUnderLamp: true, notch: AuraRoundGlass(…), child: …)` |
| `AuraStage` | a dark stage with a cone of light, for the one picture that leads | `AuraStage(light: const StageLight(at: .7), child: …)` |
| `StageLight`, `AuraStageLight` | where the lamp hangs and how wide it falls | `StageLight(at: .5, floor: .82)` |
| `AuraDrawnStage` | a stage where nobody gave a photograph | `AuraDrawnStage(seed: seedOf(id))` |
| `LightOnTheFloor` | the light that falls out of an open window or a niche onto the ground in front of it; none where it is dark inside | `LightOnTheFloor(strength: isOpen ? 1 : 0)` |
| `AuraHanging`, `CordsPainter` | what hangs from above on two cords: it swings a little as the reader comes in, once, and hangs still | `AuraHanging(child: CustomPaint(painter: CordsPainter(sand, drop: 24), child: …))` |
| `AuraNight` | everything inside wears the night | `AuraNight(child: …)` |
| `AuraGlass`, `GlassPainter`, `GlassBudget` | glass that blurs, only at the places the theme names; a page has a few of them and no more | `AuraGlass(look: look, place: GlassPlace.header, child: …)` |
| `PhoneStrength` | the one answer to what a phone keeps up with, in three steps: blur, what moves on its own, the size of pictures and how far ahead a page is made ask it and nothing else. A strong phone draws everything as designed | `PhoneStrength.instance.level` |
| `GroundPainter` | paints the ground | used by `AuraGround` |
| `AuraRoundGlass`, `AuraRoundPlate` | a round button over a picture or in a notch; the disc alone, which gives its icon the ink that is read on it | `AuraRoundGlass(icon: Icons.add, label: …, onTap: …)` |

## 5. Photographs

| Part | For | Example |
|---|---|---|
| `AuraNiche` | a photograph in an arch, 84 × 104, `isChosen` lights it | `AuraNiche(isChosen: true, child: photo)` |
| `AuraMedal` | the round one | `AuraMedal(size: 76, child: photo)` |
| `AuraWindow` | a photograph cut to any outline, dimmed a little after dark | `AuraWindow(outline: …, child: photo)` |
| `AuraGoingOver` | a photograph at the head of a pane that goes over into it | `AuraGoingOver(into: garden.paneOver, child: photo)` |
| `AuraEmergingPicture` | a large picture that goes out **above** its words | `AuraEmergingPicture(height: 420, picture: …, words: …)` |
| `AuraPhotoTile` | a photograph with words on a veil at its foot | `AuraPhotoTile(photo: …, words: …, onTap: …)` |
| `AuraGallery` | the photographs of a product, pushed aside with the finger, with their thumbnails in niches | `AuraGallery(…)`, used by the product page |
| `AuraLead`, `AuraLeadingPicture` | the picture that begins a page behind its header and moves slower than it | used by the home |
| `SharedPhoto` | a photograph that travels to the next page | see chapter 8 |
| `AuraPictureOrLetter`, `AuraLetter` | the picture of a category, or its first letter | `AuraPictureOrLetter(name: …, picture: url)` |

Words never lie on a photograph without the night under them. Photographs decode at the size they are drawn.

## 6. Parts of a page

**The page.** `AuraPage` (large name that gathers into the header, refresh, bottom bar, safe areas), `AuraHeading` for a group, `AuraActionBar` for the button under the thumb, with a `summary` above it (it floats where the app's own bar floats, and the page goes out before it), `AuraPayLine` inside it where something is paid: the total beside its button, and above it where the amount is long, `AuraPinned` for a row that stays (`AuraPinned.telling` where it says more once the page runs beneath it, such as the name that has scrolled away), `AuraRoundButton` in the header, `AuraRefresh` where a page is not a `AuraPage`. `AuraPage(field: …)` keeps one field in the header, where the page is about what is written in it; `AuraPage.headerOf(context)` is how high the header is, for a picture that begins behind it. A page writes its name once: `beginsWithItsName` where the page itself begins with it, `isNamedByItsHead` where the heading its merchant stood over it is its name. `AuraNightPage` stands around a page on which it is evening by day as well.

**Rows and panels**

| Part | For | Example |
|---|---|---|
| `AuraPanel` | a pane with a name | `AuraPanel(title: …, child: …)` |
| `AuraRows`, `AuraRow` | an open list of ways on | `AuraRows(children: [AuraRow(icon: …, title: …, onTap: …)])` |
| `AuraMark` | the round mark at the beginning of a row | `AuraMark(icon: Icons.lock_outline)` |
| `AuraFact` | a name and its value | `AuraFact(total, written, isStrong: true)` |
| `AuraFold` | questions and answers, details | `AuraFold(title: …, child: …)` |
| `AuraTally` | how many of something | `AuraTally(3)` |
| `AuraAbout` | what a form is about: photograph, name, facts | `AuraAbout(picture: url, name: …, facts: […])` |
| `AuraRated` | what others gave a product or a shop, in one line: the star, the average, and how many they were | `AuraRated(average: 4.2, reviews: 127)` |
| `AuraNeed` | what an order cannot go on without: its rim is the lamp's while it is still to be chosen, and quiet once it is; asked to go on without it, `isMissing` says so in it | `AuraNeed(icon: …, title: …, isGiven: false, onTap: …)` |
| `AuraCallOrWrite` | the ways to a person of the shop, two cards of one height | `AuraCallOrWrite(telephone: …, email: …)` |
| `AuraStars`, `AuraPictures` | a rating given with lamps; pictures added in niches | `AuraStars(taken: 4, onTake: …)` |

**What is chosen**

| Part | For | Example |
|---|---|---|
| `AuraSegments` | two to four views of one page | `AuraSegments(labels: […], index: 0, onSelect: …)` |
| `AuraTabs` | several shelves or parts under one heading, however many | `AuraTabs(labels: […], index: 0, onSelect: …)` |
| `AuraChip` | a filter; `isGone` strikes through what cannot be had | `AuraChip(label, isOn: true, onTap: …)` |
| `AuraChoice` | one of several with an explanation: address, way to pay | `AuraChoice(title: …, isChosen: …, onTap: …)` |
| `AuraStepper` | a quantity; with `onWrite` a touch on the number lets it be typed | `AuraStepper(look: look, quantity: 2, …)` |
| `AuraSearchField` | a field that finds; `drawnOn(look)` for a field of another kind | `AuraSearchField(controller: …, hint: …, onSearch: …)` |
| `SearchExamples` | what may be asked, one after the other, in the field's hint | `SearchExamples(usual: hint, builder: …)` |
| `AuraTick` | whether something is chosen or agreed to; with `words` the whole line is one thing to touch and is read once | `AuraTick(label: …, isChosen: true, onTap: …, words: Text(…))` |

**A form** stands in groups that say what they ask for: `AuraFieldGroup('who you are', children: [CustomTextFieldWidget(…), …])`. A field carries its name inside it, lifts it as it is written in, and says beside itself what is wrong with it; `fieldPlate(look, …)` is that plate for a field of another kind. What is one of a closed list is a `AuraChosenField`, which looks like a field and opens a sheet. Where the list is too long to be held on the phone, `askWith` opens a sheet that asks the shop for it a page at a time: `PlaceSheet` does it for the places of an address.

**Buttons.** `CustomButton` is the usual one, `AuraButton` the same with everything open. A button that asks the server shows its own work: `ButtonStage.ready`, `working`, `done`, `failed`, and keeps its size. `AuraPress` makes anything pressable: light comes in 160 ms, goes in 420. The words name what happens; no arrow stands on a button. `note` is a second line in the button, such as the price of what is chosen. A card that puts its product into the bag mixes in `OrdersFromACard` and shows `OrderRoundButton`: the photograph flies only once the shop has said yes, and a refusal shakes the card once and says why.

**Sheets and words that pass**

| Part | For | Example |
|---|---|---|
| `AuraSheet` | everything that comes from below; `photo` is the thing it is about, in a niche beside its name | `AuraSheet(title: …, action: …, child: …)` |
| `AuraConfirm` | a question before something happens, with the `photo` of what it is about | `AuraConfirm(title: …, confirm: …, onConfirm: …)` |
| `AuraNotice` | a whole page that says one thing before the garden's gate: an update, the shop at rest | `AuraNotice(object: AuraScene.gift, title: …, note: …, foot: CustomButton(…))` |
| `KeptCopyNote` | of when the prices on screen are, while the shop cannot be asked: it stands on the bar of the shell and goes by itself | the shell has it |
| `ShopOutOfReach` | that page where the shop cannot be opened: no connection, or no answer | `ShopOutOfReach(hasConnection: false)` |
| `GardenGate` | the gate itself: it opens as far as what is asked for is done; `high` where it has more of the screen | `GardenGate(opening: .5, object: …)` |
| `CustomToast` | a word that goes by itself, through `showCustomSnackBarWidget` | |

**A page a customer signs in on** (`lib/features/auth/widgets/door.dart`) is the gate over a sheet that always reaches the foot of the screen. A short form leaves the gate more of it, a long one less, so that nothing under a form stands empty.

**A state** is told by a fill **and** a word: `AuraStatus(label, tone: AuraTone.good)`, and the texture alone as `AuraFilled`. Dots are new, hatch confirmed, gloss being prepared, solid on the road, emerald with a check arrived, a rose outline went back. `AuraSteps` with `AuraStep` is a road from station to station, `AuraWay` the piece between two.

**What a shop has**

| Part | For | Example |
|---|---|---|
| `ProductWidget` | a product, in the kind of card the theme chose | `ProductWidget(productModel: product, style: ProductCardStyle.standard)` |
| `AuraProducts`, `AuraRail` | a grid; a row to push aside | `AuraRail(products: …)` |
| `AuraShelf`, `AuraBoard` | things standing side by side on one board, what is told of each under it: the favourites | `AuraShelf(standing: […], told: […])` |
| `AuraProductList` | a page's whole list: bones, products, pages, nothing | `AuraProductList(products: null)` |
| `AuraPager` | asks for the next page near the end of any sliver | `AuraPager(controller: …, sliver: …, …)` |
| `AuraSmallProduct`, `AuraSmallProductBones`, `AuraCounter` | a small one; a row of them on the edge of a stage | `AuraCounter(products: …, …)` |
| `ProductPhoto`, `ProductWords`, `ProductPrice` | the photograph of a product in any outline, with its heart and its signs, one of them on a narrow photograph and the rest behind a touch on it; who makes it, what it is called, what others gave it; what it costs. For a page that shows its products in a shape of its own and not on the card | `ProductPhoto(product, photo: key, place: 'offers')`, `ProductPrice(product, photo: key)` with the button that puts it into the bag |
| `ProductShades` | the real colours of a product under its words: a touch shows it in that colour and puts it into the bag so. Nothing where the shop sends none | `ProductShades(product, picked: shade, onPick: …, onMore: …)` |
| `WayToProduct` | what is told of a product beside its photograph leads to its page too; a button within keeps its own touch | `WayToProduct(product, tag: WayToProduct.tagOf(product, place), child: …)` |
| `AuraName` | the name of a product, never cut to its last word; `withoutMaker` where the maker stands above; `found` lights the letters that were looked for | `AuraName(name, style: …)` |
| `AuraWholeWords` | words in a narrow place, such as under an arch: they step down until the longest has room, so that none is broken in the middle | `AuraWholeWords(Text(name, …))` |
| `AuraEvenLines` | a sentence in the middle of a page: its lines are about equally long, so that no word is left alone on the last one. `AuraEmpty` uses it by itself | `AuraEvenLines(Text(words, textAlign: TextAlign.center, …))` |
| `AuraPrice`, `AuraFormerPrice`, `AuraSaving`, `AuraTag` | price, price before, what is saved, a sign. With a `button` the round one stands beside the amount where all of it has room, and one line lower where it has not | `AuraPrice(written, former: before, saving: saving)` |
| `LaterForAProduct`, `LaterForTheBasket` | what a price may be paid in later (`lib/features/pay_plans`): the companies to look at, the plan of the open one in a sentence, its payments as beads as long as they are large, today's full and the later ones open, and the way to all of them in `PlansSheet`. Nothing where the shop shows none. Every figure is the shop's own text, for a plan is the company's and the app works nothing out; the logo is the file the shop has from the company, else the name | `LaterForAProduct(choice: choice)` directly under `ChoicePrice` |
| `AuraPriceTag` | what is saved, on a paper tag that hangs from the thing on a cord | `AuraPriceTag(saving)` |
| `AuraArch`, `AuraArches`, `AuraArchRow` | a category; a page of them; a row of them | `AuraArchRow(count: …, arch: …)` |
| `AuraBrand`, `AuraMarkPlate` | the mark of a maker on ivory | `AuraBrand(name: …, mark: url, onTap: …)` |
| `AuraAll` | the way to everything, at the end of a row | `AuraAll(onTap: …)` |
| `AuraPageLogo`, `AuraFlower` | the shop's own mark; its flower | `const AuraPageLogo()` |

**Narrowing a list** (`lib/common/narrowing/`). A `Narrowing` is everything a list is narrowed by and the order it stands in. `askForNarrowing(context, offer: …, now: …)` opens the one sheet that asks for it and gives back what was chosen. `NarrowingButton` opens it from the header, `NarrowedBy` keeps every choice in sight and takes one back at a touch, and `NarrowedProducts` asks the shop for the first part of a list and for all that follow with one and the same question. What can be asked depends on what the server answers to: `whatTheShopOffers`, `whatASellerOffers`.

**A page begins in light.** Where a merchant's first section over one of the app's own screens is a single picture with a heading at its side and nothing else (no way on, no look or room of its own), `AuraPage` draws it as a `ScreenHead` (`lib/features/dynamic_theme/widgets/screen_head.dart`) and not as a card: the picture lies behind the header up to the edge of the glass and goes out above the name of the page. The screen keeps its own name; what the merchant calls it stands small over that, or is the name itself where the screen says `isNamedByItsHead`. The header writes the name only once the one in the picture has gone under it. Any other section stays the banner it was made as. No screen puts a picture there of its own accord.

**A page its merchant composed** opens with `PageCover`, its first picture up to the edge of the glass, or, where no picture stands first, with `NamedPlace`. From three named parts on `PageChapters` lays their names under the header and lights the one that is read (`lib/features/dynamic_theme/widgets/`).

**What a customer holds**

| Part | For | Example |
|---|---|---|
| `AuraTicket` | a coupon: what it is worth, a tear, the rest. `.standing` is a receipt | `AuraTicket(worth: …, child: …)` |
| `AuraReceipt`, `AuraSum`, `AuraSumLine`, `AuraDots` | what a total is made of, on paper off the roll; one of its lines alone; the dotted line between two parts of a paper | `AuraReceipt(sums: [AuraSum(name, amount)], total: …)` |
| `AuraCode` | a code, copied by a tap that answers in place | `AuraCode('SUMMER')` |
| `AuraGoalBar`, `AuraGoalRing` | towards free delivery, as a road; round the bag of the bar | `AuraGoalBar(reached: .8, label: …)` |
| `AuraEntry`, `AuraLedgerFilter` | what came or went; `entriesByDay` lays them under the reader's own days, `dayInWords` names a day; which of them are shown | `entriesByDay(entries)` |

## 7. Money, figures and direction

- An amount is written by the shop's money writer (`PriceConverter`) and by nobody else. `AuraMoney(written, size: 30)` draws exactly these words, the currency and the decimals smaller, on one line that gets smaller before it breaks. Try nine digits (SYP) and three decimals (KWD).
- `AuraCount(value:, text:, write:)` moves to a new figure in 600 ms, can be caught on the way, and ends on exactly `text`. A screen reader hears `text` at once. `AuraRoll` is for a small whole number, `AuraCountMark` for the number on the bag.
- Amounts of different currencies are never added.
- Words of the other language are drawn in their own direction and still begin on the page's side: `textDirection: directionOf(words), textAlign: beginningOf(context)` (`words_direction.dart`). Inside a sentence they are written with `keptApart(words)`, or "50 ml" turns into "ml 50" in an Arabic one; `oneAfterAnother(context, names)` puts several beside each other, and `numbered(context, id)` writes the number of an order so that its sign stays before its figures.
- Where words and a figure share a line, the words get the room they need and the figure steps down a size.

## 8. Movement

Ask, do not decide: `AuraMotion.of(context)` knows the phone's wish, the customer's and the theme's.

```dart
final motion = AuraMotion.of(context);
if (motion.moves(MotionFeature.addToCart)) …
```

| What | How | Part |
|---|---|---|
| Light on a thing that is touched | in 160 ms, out 420 ms | `AuraPress` |
| A lamp, a chosen place, a ring | a spring that is caught and goes on (`AuraSpring.tight`, `.soft`) | `AuraFollow` |
| What fills the whole screen, a story or a picture | it goes with the hand that pulls it down, and springs back or is gone | `AuraPulledAway(onGone: …, child: …)` |
| What opens or closes within a page | the page makes room for it; without any time the room is there at once, where a bare `AnimatedSize` breaks the page it stands in | `AuraGrows(duration: motion.duration, child: …)` |
| A pane whose figure changed | lights up once, 900 ms | `AuraFlash(of: amount, …)` |
| A figure | 600 ms | `AuraCount` |
| A bar, a liquid | 620 ms, once | `AuraGoalBar` |
| The shop said no | one short shake, the reason in words | `AuraShake(refusals: n, child: …)` |
| Something is there for the first time | once, and never again for the same thing | `AuraReveal`, `Arrival` |
| Into the bag | the photograph flies, after the server said yes | `flyToBasket(photoKey, url)`, `BasketMark` |
| From a card to its page | the photograph travels, the page's light comes up after it | `SharedPhoto` |
| From page to page | the old one goes out, the new one lights up | `AuraPageTransitionsBuilder` |
| A part that comes with a page | with the page's light | `AuraComesUp` |
| An order is through | two halves close into one, once | `AuraFilmStrip(AuraFilm.ringsLink)` |
| A bar that makes room | while the page goes on | `AuraStepsAside` |
| Day to night | from the button that was touched | `ThemeToggle`, `ThemeReveal` |

A card and its page share a photograph like this; the tag has to be the same on both sides and only once on a page:

```dart
SharedPhoto(tag: 'offers-${product.id}', child: photo);
context.push(RouterHelper.getProductDetailsRoute(
    slug: product.slug, heroTag: 'offers-${product.id}', image: url));
```

Nothing of the app moves for ever. A row of a merchant's theme that runs by itself (its brands, its announcement, a banner that turns) stands in `WhileInSight`: out of sight it rests, and a finger holds it. Nothing follows a finger with a light, nothing that was read is hidden to be shown again. With less movement asked for, everything is there at once and still answers.

`tool/film.py` films a movement picture by picture from the app that is held open by `test/served_world/the_app_is_driven_on_a_computer.dart`, as a short film and as a strip of its pictures.

## 9. Touch

`AuraTouch` and nothing else, never while a page is scrolled.

| Call | When |
|---|---|
| `selection()` | one of several was chosen: a tab, a shade, a quantity |
| `light()` | something arrived: in the bag, among the favourites |
| `success()` | the shop said yes to something that matters |
| `error()` | the shop, or a field, said no |

`AuraPress` and the parts above call it themselves.

## 10. Waiting, nothing, no answer

- **Waiting** is drawn as the thing that is coming: `AuraBones` with `AuraBone` in the outline of what will stand there, or a ready one: `AuraSkeleton`, `ProductShimmer`, `AuraArchRow.bones()`, `AuraSmallProductBones`. No spinner in a window. `AuraRings` is for a short wait inside something, such as the next page of a list.
- **Gone**: `AuraLeaving(members: lines, idOf: …, builder: …)` folds away the line that is no longer in a list, and what stood under it comes up.
- **Nothing** is a scene, one line that says what is missing, and a way on: `AuraEmpty(scene: AuraScene.bagEmpty, title: …, note: …, action: CustomButton(…))`. Where it helps, products or categories follow. `NoInternetOrDataScreenWidget` stands the scene in a niche under a lamp; while the shop does not answer the lamp is out.
- **No answer** is `AuraNoAnswer`, which `AuraPage` shows by itself while the shop does not answer. Where the shop answered and refused, `AuraAskAgain(onAsk: …)` stands in the place of what did not come, and its button tells while it asks. The page says it, so the controller says nothing more: `ApiChecker.checkApi(answer, isQuiet: true)`. Around the bones of a page, and around the words that there is nothing, stands `AuraIfReached(child: …)`: neither is true while the shop cannot be reached, and its candle has gone out there. `AuraBones` stop shining by themselves. When the connection comes back, `Connection.isBack` has the open page and `AuraAskAgain` ask once more by themselves; a page without `onRefresh` keeps its button, for opened anew it would lose what was written into it.
- **A part that could not be drawn** is `PartThatFailed`, which the app puts there itself in a store build: a quiet pane with a way to try again, and nothing where there is no room for it.
- **A list one can leave** while its answer is on the way (another heading, another talk) counts what it asked for with `NewestList`, and gives up what comes too late.

Scenes (`AuraScene`) are our own pictures: bag, bag full, bell, bottle empty, low and full, candle out (no answer), card, chat, door (delivered), gift, heart, hourglass, lipstick chart (no figures yet), lock, megaphone, parcel, parcel open, pin, receipt, rings, rings apart, search none, shelf (no products), star, ticket, van. `AuraStill` draws one, `AuraHalo` is the light behind it. `AuraFilmStrip` plays one of six short films once, or shows a level (`AuraFilm.bottleLevel`).

## 11. Large words

`AuraHeadline` gets smaller until its words fit two lines and never breaks one. `AuraFittingWords` leaves out what has no room on a small picture, the least important first, and never the name.

## 12. For who changes the kit

- A new part goes into these two folders, is asked of the look, is drawn by day and by night, in Arabic and English, at 360 wide and with letters twice as large, and gets a line on this page.
- What is pressed is 44 at least, 48 where there is room, and says to a screen reader what it does.
- Every word a customer reads has a key in `assets/language/ar.json` and `en.json`.
- Only what the server said is shown. No invented scarcity, review, offer or clock.
- Tests that hold the kit: `garden_kit_test`, `garden_parts_test`, `garden_objects_test`, `page_kit_test`, `glass_budget_test`, `palette_contrast_test`, `motion_test` (all in `test/theme_v2/`).
