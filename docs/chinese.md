# How the game speaks Chinese 中文文案规范

From 0.34.0 on, Chinese is written first and from the scene, and the English is made from it. This page keeps every new
line in one voice.

## Voice

- Write what a storyteller would say aloud: short sentences, plain verbs, dry humour. 「灰狼来了三只，厨子先躲进了缸里。」
- No half-classical filler: not 尚、须、皆、于、之、乃、便可 where 还、要、都、在、的、就能 will do. The old scrolls, the
  villains' letters and poems may sound old, because old people wrote them.
- Never follow the English word order. If a sentence reads as a translation, start again from what happens.
- Buttons are two to six characters and begin with the verb: 派人去、收下、改天再说.
- Speech stands in 「」, names of books, plans and pages too.

## Who is who

| Meaning | Use | Not |
| --- | --- | --- |
| the player, told by the game | 你 | 您、宗主 |
| the player, spoken to by a disciple | 您、掌门 | 宗主 |
| our side | 咱们 | 我方、本门、我派 |
| our people | 弟子、咱们的人 | 门人 |
| the one behind it all | 宿敌 | 仇敌、对头 |
| those held | 囚徒 | 俘虏 |

## Words

| English | Chinese | English | Chinese |
| --- | --- | --- | --- |
| fame | 声望 | name (what people say of somebody) | 名声 |
| virtue | 功德 | mood | 心境 |
| insight | 悟性 | loyalty | 忠诚 |
| Qi | 灵气 | inner demon | 心魔 |
| relations | 交情 | root | 灵根 |
| spirit stones | 灵石，枚 | rice | 灵米，斗 |
| herbs | 灵草，株 | pills | 丹药，枚 |
| timber | 木材，根 | stone | 石料，块 |
| hide | 兽皮，张 | beast core | 妖丹，枚 |
| secret realm | 秘境 | its gate | 界门 |
| sparring yard | 演武场 | library | 藏经阁 |
| great hall | 大殿 | great formation | 护山大阵 |
| day | 天 | raiders | 山匪 |

## Numbers and lists

- Amounts are noun, number, measure: 灵石12枚. `Zh.neat` puts the measure word behind a loose number by itself.
- Effects stand side by side with a comma: 得灵米18斗，队伍悟性+4. Names and things are parted by 、 and the last by 与.
- Gains are 得, losses 失去, and what happens instead is 否则.

## In `lang/zh.tsv`

- One line is the English, a tab, the Chinese. `%s` and `%d` are holes and keep their order; ①②③ stand for the first,
  second and third hole, for another order or to leave one out. If one is circled, all of them are.
- A sentence put together from pieces deserves a line of its own. Loose pieces are only for what nobody foresaw.
- `test_plain_chinese` in `tests/run.gd` keeps sentences that once read badly. Add to it when another turns up.
