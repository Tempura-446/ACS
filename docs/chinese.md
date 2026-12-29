# How the game speaks Chinese 中文文案规范

The Chinese is written as a xianxia game made in China would write it, never as a rendering of the English. Look at what
happens on the screen, close the English, and write. This page keeps every line in one voice. (Rewritten for 1.7.1: the
chatty voice of 0.34 to 1.7 read like a translation.)

## Three voices

- **Effects and rules**: the set phrases of the genre, name first, number after. 伤害+20%，聚气速度+15%，突破成功率-5%，气血+25%。
  Not 出手重20%, 聚气快15%, 活得也长.
- **Goals, hints and buttons**: a clear verb and its object. 建造一座藏经阁。可在「库房」中下达订单。 Not 盖一间, 找人去做, 把事情了了.
- **What happens, lore and speech**: plain modern prose, spare and dry. The world comes from the right nouns and verbs
  (寿元、破境、份例、巡山、水米未进), never from classical filler. Aim for the restraint of a good modern xianxia novel.

## What gives a translator or a machine away

- 此、皆、尚、已然、之时、便 sprinkled on to sound old. One in a line at most, and only where speech would have it.
- 被 where Chinese turns the sentence round: 屋顶掀了, not 屋顶已被掀翻.
- A two-word start and a pause: 「此物，足以传世。」「当年，你废了……」 Take the comma out.
- English sayings and punch lines carried over: 墨迹未干 with no paper in sight, 我愿意 at a proposal, 来看看你的.
- Old and new in one breath: 老身 with 年轻那会儿, 拔得头筹 with 奖品, 全员, 页面, 优质, 各项因素.
- Court and army words for sects: 俸禄, 御膳, 举兵, 战火. Sects have 份例, 膳堂, 大举来犯.
- Every sentence in the same four-and-four beat. Break it with a short plain one.

## Grammar

- Chinese order: time, place, condition, then what happens.
- Leave out 你、他、她、它、自己、一个、着、的 wherever the sentence stands without them. One subject carries several verbs.
- No English clause hung on behind with a comma. What modifies stands in front.
- A joke that lives on English words is replaced by one that works in Chinese, or by a quiet line.
- Disciples cushion a refusal; only an enemy is blunt to a sect master.
- Use ①②③ whenever Chinese wants the holes in another order.

## Who is who

| Meaning | Use | Not |
| --- | --- | --- |
| the player, told by the game | 你 | 您、宗主 |
| the player, spoken to by a disciple | 您、掌门 | 宗主 |
| our side, in events and annals | 本宗 | 咱们、我方 |
| the sect as a thing, rules and hints | 宗门 | 本宗 |
| our side, in a fight | 我方，against 敌方 | 咱们 |
| our side, in speech | 我宗、咱们（common folk） | 我方 |
| our people | 弟子、同门 | 咱们的人、门人 |
| the one behind it all | 宿敌 | 仇敌、对头 |
| those held | 囚徒 | 俘虏 |

## Words

| English | Chinese | English | Chinese |
| --- | --- | --- | --- |
| fame | 声望 | name (what people say of somebody) | 名声 |
| virtue | 功德 | mood | 心情 |
| insight | 悟性 | loyalty | 忠诚 |
| Qi | 灵气 | inner demon | 心魔 |
| relations between sects | 关系 | bond between two people | 交情 |
| wages | 份例 | heir | 少掌门 |
| kitchen | 膳堂 | thunder altar | 渡劫台 |
| ward tower | 阵塔 | guard | 守山 |
| everyone | 全宗 | root | 灵根 |
| spirit stones | 灵石，块 | rice | 灵米，斗 |
| herbs | 灵草，株 | pills | 丹药，枚 |
| timber | 木材，根 | stone | 石料，块 |
| hide | 兽皮，张 | beast core | 妖丹，枚 |
| secret realm | 秘境 | its gate | 界门 |
| sparring yard | 演武场 | library | 藏经阁 |
| great hall | 大殿 | great formation | 护山大阵 |
| last formation | 绝阵 | market of the world | 坊市 |
| disciples' market | 市集 | relay station | 驿站 |
| court | 院落 | drawing | 图纸 |
| form of the sect | 境（宗门五境） | plan of the sect | 布局图, its rating 格局 |
| picture of the mountain | 仙山图 | our name (rank) | 名望 |
| day | 日（in speech 天） | raiders | 山匪、外敌、来敌 |

## Numbers and lists

- In a sentence: number, measure, noun, 12块灵石. As an effect: noun, sign, number, 灵石+12. Never 灵石12枚. `Zh.neat`
  puts the measure word to a loose number by itself.
- Effects stand side by side with a comma: 获得18斗灵米，队伍悟性+4. Names and things are parted by 、 and the last by 与.
- Gains are 获得, losses 失去, and what happens instead is 否则.

## In `lang/zh.tsv`

- One line is the English, a tab, the Chinese. `%s` and `%d` are holes and keep their order; ①②③ stand for the first,
  second and third hole, for another order or to leave one out. If one is circled, all of them are.
- A sentence put together from pieces deserves a line of its own. Loose pieces are only for what nobody foresaw.
- `test_plain_chinese` in `tests/run.gd` keeps sentences that once read badly. Add to it when another turns up.
