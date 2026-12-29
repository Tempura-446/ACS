# How the game speaks Chinese 中文文案规范

The Chinese is written as a xianxia game made in China would write it, never as a rendering of the English. Look at what
happens on the screen, close the English, and write. This page keeps every line in one voice. (Rewritten for 1.7.1: the
chatty voice of 0.34 to 1.7 read like a translation.)

## Three voices

- **Effects and rules**: the set phrases of the genre, name first, number after. 伤害+20%，聚气速度+15%，突破成功率-5%，气血+25%。
  Not 出手重20%, 聚气快15%, 活得也长.
- **Goals, hints and buttons**: a clear verb and its object. 建造一座藏经阁。可在「库房」中下达订单。 Not 盖一间, 找人去做, 把事情了了.
- **What happens, lore and speech**: plain modern prose with a wuxia novel's cadence: four-character pairs where they come by
  themselves, 之、皆、便、已、仍 in measure. 「一柄狭长灰剑，从未饮血。」 Common folk may talk like common folk; elders and sect masters do not.

## Grammar

- Chinese order: time, place, condition, then what happens. 「墨迹未干，赵某便将剑买了去。」 Not 买下了剑，墨都还没干.
- Leave out 他、她、它、他们、一个、着、的 wherever the sentence stands without them. One subject carries several verbs.
- No English clause hung on behind with a comma. What modifies stands in front.
- A joke that lives on English words is replaced by one that works in Chinese, or by a quiet line.
- Use ①②③ whenever Chinese wants the holes in another order.

## Who is who

| Meaning | Use | Not |
| --- | --- | --- |
| the player, told by the game | 你 | 您、宗主 |
| the player, spoken to by a disciple | 您、掌门 | 宗主 |
| our side, told by the game | 宗门、本宗 | 咱们、我方 |
| our side, in speech | 我宗、咱们（common folk） | 我方 |
| our people | 弟子、同门 | 咱们的人、门人 |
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
| day | 日（in effects 天） | raiders | 山匪、来敌 |

## Numbers and lists

- Amounts are noun, number, measure: 灵石12枚. `Zh.neat` puts the measure word behind a loose number by itself.
- Effects stand side by side with a comma: 得灵米18斗，队伍悟性+4. Names and things are parted by 、 and the last by 与.
- Gains are 得, losses 失去, and what happens instead is 否则.

## In `lang/zh.tsv`

- One line is the English, a tab, the Chinese. `%s` and `%d` are holes and keep their order; ①②③ stand for the first,
  second and third hole, for another order or to leave one out. If one is circled, all of them are.
- A sentence put together from pieces deserves a line of its own. Loose pieces are only for what nobody foresaw.
- `test_plain_chinese` in `tests/run.gd` keeps sentences that once read badly. Add to it when another turns up.
