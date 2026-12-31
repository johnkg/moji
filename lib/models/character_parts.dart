/// Selected modern shapes, checked against the entries in docs/character-parts.md.
/// A visual comparison is not a claim about the origin of a character.
class CharacterParts {
  const CharacterParts(this.radical, this.note, {this.other, this.memory, this.mandarinRadical, this.alternate});

  final String radical;
  // A second dictionary may use a different key for the same shape.
  final String? mandarinRadical;
  final String? alternate;
  final String? other;
  final String note;
  final String? memory;

  bool matches(String query, {required bool radicalsOnly, String scope = 'all'}) {
    if (query.isEmpty || alternate == query) return true;
    if (mandarinRadical != null) {
      // Both parts remain visible even when only one is the lookup key.
      if (query == radical) return !radicalsOnly || scope != 'zh';
      if (query == mandarinRadical) return !radicalsOnly || scope != 'ja';
    }
    if (radical == query) return true;
    // Include the full and left-side forms in the person family.
    if (const {'人', '亻'}.contains(query) && const {'人', '亻'}.contains(radical)) {
      return true;
    }
    if (const {'艸', '艹'}.contains(query) && const {'艸', '艹'}.contains(radical)) {
      return true;
    }
    return !radicalsOnly && other == query;
  }
}

const characterParts = <String, CharacterParts>{
  '円': CharacterParts('冂', 'The outer frame is open at the bottom. The short vertical inside it stops at the crossbar.'),
  '年': CharacterParts('干', 'Find the two lower horizontal bars crossed by a long vertical stroke. That is where to look for 干.'),
  '金': CharacterParts('金', 'The whole form is the radical. Under the peaked top, look for two short strokes on opposite sides of the center line.'),
  '土': CharacterParts('土', 'Compare the two bars. The bottom one extends farther on both sides of the vertical stroke.'),
  '毎': CharacterParts('毋', 'Jitenon groups 毎 with 母 under 毋. In the Japanese form 毎, a vertical stroke runs through the lower box.'),
  '山': CharacterParts('山', 'The center stroke rises above the two sides. All three meet the same base.',
      memory: 'Picture three peaks with the tallest one in the middle.'),
  '川': CharacterParts('川', 'Follow the three separate downward strokes. Unlike 山, they have no connecting base. Jitenon groups 川 and 巛 together.',
      alternate: '巛'),
  '手': CharacterParts('手', 'Trace the long hook down through two horizontal bars. Compare the slanted hand shape at the top of 看.'),
  '耳': CharacterParts('耳', 'Two short bars sit between the upright strokes. The right upright extends below the bottom bar.'),
  '子': CharacterParts('子', 'Look for the long crossbar through the curved hook. Compare its position below the cover in 学 and beside 女 in 好.'),
  '母': CharacterParts('毋', 'Look for one dot above the crossbar and one below. Compare the continuous inner line in 毎.'),
  '父': CharacterParts('父', 'Two short strokes sit above two longer crossing strokes. Find the same shape at the top of 爸.'),
  '小': CharacterParts('小', 'A long central hook separates two shorter strokes. Compare 少, which adds a long diagonal below.'),
  '先': CharacterParts('儿', 'Look below the long horizontal bar. The left leg curves away and the right leg turns up at the end.'),
  '来': CharacterParts('木', 'The lower cross and spreading strokes form a tree shape. Compare 米, which lacks the long bar at the top of 来.'),
  '食': CharacterParts('食', 'The whole character is the radical. Compare the narrower form on the left of Japanese 飲 with the simplified 饣 in Mandarin 饭.'),
  '飲': CharacterParts('食', 'The food radical occupies the left side. On the right, the bottom of 欠 opens into two spreading strokes.', other: '欠'),
  '外': CharacterParts('夕', 'Find 夕 on the left. On the right, a short stroke branches off the vertical line of 卜.', other: '卜'),
  '車': CharacterParts('車', 'One vertical line crosses the central box and both long horizontal bars.',
      memory: 'Imagine an axle running through the middle of a cart.'),
  '駅': CharacterParts('馬', 'The horse radical narrows to fit beside 尺. Look for the row of four short strokes at the bottom left.', other: '尺'),
  '听': CharacterParts('口', 'The small box on the left is the radical. Compare the right side 斤 with the same shape in 新.', other: '斤'),
  '做': CharacterParts('亻', 'The narrow person radical is on the far left. The rest of the character forms 故.', other: '故'),
  '写': CharacterParts('冖', 'The cover 冖 has no dot above it. Compare the dotted roof of 家. Below the cover is 与.', other: '与'),
  '分': CharacterParts('刀', 'Look below the two spreading strokes of 八 for the hooked blade shape 刀.', other: '八'),
  '东': CharacterParts('一', 'The top horizontal stroke is the dictionary key. Look for the central hook between the two short lower strokes.'),
  '西': CharacterParts('覀', 'Hàndiǎn files 西 under 覀. In 西, look for the inward curve and the bent stroke inside the box.'),
  '南': CharacterParts('十', 'The cross at the top is the radical. Below it, an open-bottomed frame surrounds the inner strokes.', other: '冂'),
  '长': CharacterParts('长', 'The full simplified character is the radical. Follow the long upright stroke as it turns up toward the right at the bottom.'),
  '太': CharacterParts('大', 'Compare 太 with 大. Look for an extra dot between the two spreading strokes.'),

  '七': CharacterParts('一', 'Follow the long crossbar, which can tilt upward. The other stroke crosses it and turns to the right below it.'),
  '八': CharacterParts('八', 'Two strokes spread apart toward the bottom. Compare the lower pair in 六.'),
  '九': CharacterParts('乙', 'Jitenon indexes the bent stroke under 乙. Hàndiǎn uses the leftward sweep 丿. Both strokes are visible in 九.',
      mandarinRadical: '丿'),
  '百': CharacterParts('白', 'Cover the long top stroke 一 and look for 白 below it. The short slant belongs to 白.', other: '一'),
  '千': CharacterParts('十', 'A short sloping stroke sits above 十. Compare 午, which adds a horizontal line below its short slant.'),
  '万': CharacterParts('一', 'Start at the long top bar. Below it, a slant extends to the left of a bent stroke with a hook.'),
  '火': CharacterParts('火', 'Find the two short strokes on either side of the center. Compare the long spreading strokes below them with 八.'),
  '水': CharacterParts('水', 'A vertical hook runs through the middle. Look for the bent stroke on its left and two separate strokes on its right.',
      memory: 'Picture a stream splitting around a post.'),
  '有': CharacterParts('月', 'The lower part looks like 月. Compare 朋, where two copies of that shape stand side by side.'),
  '哥': CharacterParts('口', 'Find two small boxes, one above the other. The lower section has the shape 可, with a hook at the bottom right.', other: '可'),
  '弟': CharacterParts('弓', 'Look for the bends of 弓 in the middle. A long vertical stroke runs through them.'),
  '家': CharacterParts('宀', 'The roof shape 宀 sits over 豕. Look for a curved hook and spreading strokes below the roof.', other: '豕'),
  '肉': CharacterParts('肉', 'The whole form is the radical. Inside the outer frame, find two stacked shapes resembling 人.', other: '人'),
  '读': CharacterParts('讠', 'The simplified speech radical sits beside 卖. Compare the right sides of 读, 说 and 谁.', other: '卖'),
  '红': CharacterParts('纟', 'Look for the narrow thread radical on the left. The straight lines of 工 on the right contrast with the bends on the left.', other: '工'),
  '白': CharacterParts('白', 'The short slant above the box distinguishes 白 from 日. Find the same shape on the left of 的.'),
  '黑': CharacterParts('黑', 'The whole form is the radical. The four dots 灬 at the bottom are a visual match for the radical in 点.',
      other: '灬', memory: 'Imagine four ink drops under a stamp.'),
  '新': CharacterParts('斤', 'The lookup radical is on the right. Compare the short sloping stroke at the top of 斤 with the horizontal lines in 亲 on the left.', other: '亲'),
  '那': CharacterParts('阝', 'Look on the right for 阝. Compare 哪, where a small 口 appears to the left of the entire 那 shape.'),

  '四': CharacterParts('囗', 'The outer frame wraps around two strokes. Compare 国, where the same frame surrounds 玉.'),
  '六': CharacterParts('八', 'Look for 亠 above two spreading strokes. Jitenon uses the lower pair for lookup and Hàndiǎn uses the top.',
      mandarinRadical: '亠'),
  '上': CharacterParts('一', 'The long horizontal stroke sits at the bottom. In 下 the long stroke is at the top.',
      memory: 'Imagine the upright stroke standing on a floor in 上 and hanging from a ceiling in 下.'),
  '生': CharacterParts('生', 'The whole character is the radical. Follow the vertical stroke through the two shorter bars to the long base.'),
  '行': CharacterParts('行', 'Jitenon lists both the whole form and its left side 彳. Compare the same left side in 很.',
      alternate: '彳'),
  '饭': CharacterParts('饣', 'The narrow food radical sits on the left of this simplified form. Look for 反 on the right.', other: '反'),
  '米': CharacterParts('米', 'The whole character is the radical. Compare the lower part with 木 and notice the extra pair of strokes at the top.',
      other: '木', memory: 'Picture two grains of rice balanced above a tree.'),
  '午': CharacterParts('十', 'Look for a cross below a short sloping stroke and a short horizontal line. The cross is the lookup key.'),
  '高': CharacterParts('高', 'The whole form is the radical. Find one 口 below the top bar and another inside the lower frame.', other: '口'),
  '谁': CharacterParts('讠', 'Compare 谁 and 说. Both have the simplified speech radical on the left. On the right of 谁, find 隹.', other: '隹'),
  '二': CharacterParts('二', 'Two separate horizontal strokes make up the radical. The lower stroke is usually longer.'),
  '中': CharacterParts('丨', 'The vertical stroke runs through the box and extends past both edges. Compare 个, where the stroke stops below the top.',
      other: '口', memory: 'Picture a line drawn through the middle of a window.'),
  '老': CharacterParts('耂', 'Follow the long diagonal across the upper part. Below it, look for the small hooked shape 匕.', other: '匕'),
  '师': CharacterParts('巾', 'In this simplified form, look below the horizontal line on the right for 巾. Its central stroke extends down past the frame.'),
  '说': CharacterParts('讠', 'The simplified speech radical sits on the left. Look for 兑 on the right.', other: '兑'),
  '点': CharacterParts('灬', 'The row of four dots at the bottom is the lookup radical. The top is 占.',
      other: '占', memory: 'Imagine four little lights under a sign.'),
  '哪': CharacterParts('口', 'A small 口 sits to the left of 那. Cover the left side to see the difference between 哪 and 那.', other: '那'),
  '三': CharacterParts('一', 'Look for three separate horizontal lines. Compare 二, which has its own two-line radical.'),
  '五': CharacterParts('二', 'Find the two outer horizontal strokes first. The extra strokes between them distinguish 五 from 二.'),
  '今': CharacterParts('人', 'The two sloping strokes at the top form a roof. Compare 个, which has just one vertical stroke under the roof.'),
  '大': CharacterParts('大', 'The crossbar meets two spreading strokes. Compare 天, which has one more bar above.'),
  '下': CharacterParts('一', 'The long top stroke is the radical. A vertical stroke descends from it, with a short stroke on the right.'),
  '爸': CharacterParts('父', 'The strokes of 父 cross above 巴. Look for the long turn at the bottom of 巴.', other: '巴'),
  '朋': CharacterParts('月', 'Two copies of 月 stand side by side. Compare 明, where only the right half has that shape.',
      memory: 'Picture two friends standing shoulder to shoulder.'),
  '友': CharacterParts('又', 'Look for 又 at the lower right. Its two strokes cross beneath a long horizontal line.'),
  '买': CharacterParts('乙', 'Hàndiǎn files this simplified character under 乙. Look for a bent stroke across the top of 头.', other: '头'),
  '多': CharacterParts('夕', 'Look for 夕 twice. The lower copy sits slightly to the right of the upper one.'),
  '少': CharacterParts('小', 'Compare 小 with 少. A long slant sweeps down toward the left under the smaller strokes.', other: '丿'),
  '北': CharacterParts('匕', 'Find 匕 on the right. Its bottom stroke turns right, away from the short rising stroke on the left.'),
  '京': CharacterParts('亠', 'A dot and a horizontal line form the top radical. Look for 口 in the middle and 小 below it.', other: '小'),
  '个': CharacterParts('人', 'The radical is the pair of sloping strokes at the top. The straight line below is a visible part.', other: '丨'),
  '我': CharacterParts('戈', 'Trace the long sloping hook toward the lower right. Look above it for the small dot of 戈.'),
  '是': CharacterParts('日', 'The box at the top is 日. Notice the separate horizontal stroke underneath it.'),
  '月': CharacterParts('月', 'The left edge curves outward below the two inner lines. In 明 this shape appears on the right, while 日 is the radical.'),
  '天': CharacterParts('大', 'Compare 大 with 天. The extra horizontal line sits above the longer crossbar.', other: '一'),
  '一': CharacterParts('一', 'The single horizontal stroke is the whole character. Notice the matching top stroke in 不.'),
  '这': CharacterParts('辶', 'In this simplified form, 辶 runs along the left and under 文.',
      other: '文', memory: 'Picture 文 riding on a long, low skateboard.'),
  '不': CharacterParts('一', 'The top horizontal stroke is the lookup key. Below it, notice a vertical stroke between two slanting ones.'),
  '很': CharacterParts('彳', 'On the left, notice two short slants above a vertical stroke. Compare that shape with the simpler 亻 in 他.', other: '艮'),
  '想': CharacterParts('心', '心 sits beneath 相. Inside 相, look for 木 on the left and 目 on the right.', other: '相'),
  '的': CharacterParts('白', 'The short slant above the box distinguishes 白 from 日. The right side is 勺.', other: '勺'),
  '去': CharacterParts('土', 'Find 土 above 厶. The longer horizontal stroke of 土 separates the two parts.', other: '厶'),
  '书': CharacterParts('乛', 'Hàndiǎn lists this simplified form under a bent stroke. Look for the vertical stroke crossing two horizontal segments.'),
  '十': CharacterParts('十', 'The two crossing strokes form the entire radical. The same cross appears to the right of 亻 in 什.'),
  '学': CharacterParts('子', 'Find 子 below the cover. Compare the deck readings gaku in Japanese and xué in Mandarin.', other: '冖'),
  '国': CharacterParts('囗', 'The enclosure 囗 surrounds 玉. Compare it with the smaller mouth radical 口 beside 乞 in 吃.',
      other: '玉', memory: 'Picture a jewel inside a square case.'),
  '什': CharacterParts('亻', 'The person radical sits beside 十. Compare 十 alone, where the cross is itself the radical.', other: '十'),
  '么': CharacterParts('丿', 'The short stroke at the top slants down to the left. Look for 厶 directly beneath it.', other: '厶'),
  '里': CharacterParts('里', 'The whole character is the radical. Look for a 田 shape at the top with its central line continuing down.', other: '田'),
  '雨': CharacterParts('雨', 'Look for two pairs of short strokes inside the frame. Compare the flatter shape at the top of 電.'),
  '電': CharacterParts('雨', 'The rain radical spans the top. Below it, a vertical stroke passes through the box and turns to the right.'),
  '目': CharacterParts('目', 'Two horizontal lines divide the inside of 目. Compare 日, which has only one.'),
  '見': CharacterParts('見', 'The top looks like 目, but the whole character 見 is the dictionary radical.',
      other: '目', memory: 'Imagine an eye on two legs walking over to see something.'),
  '看': CharacterParts('目', 'The eye radical sits below a slanted form of 手. Compare the position of 目 in 見.',
      other: '手', memory: 'Picture shading your eyes with a hand to look into the distance.'),
  '花': CharacterParts('艸', 'The grass radical takes the shape 艹 above 化. Compare the same top in 茶 and 菜.',
      other: '化'),
  '茶': CharacterParts('艹', 'Look for the grass radical across the top and a pair of spreading strokes in the middle.'),
  '菜': CharacterParts('艹', 'The top matches 茶. Below it, look for 采 with its short strokes above a tree shape.',
      other: '采'),
  '木': CharacterParts('木', 'The whole character is the radical. Compare the narrower left side of 校.'),
  '本': CharacterParts('木', 'Look for the short horizontal line across the lower part of 木. Compare the two deck meanings before translating.'),
  '校': CharacterParts('木', '木 is on the left and 交 on the right. Compare Japanese kou with Mandarin xiào.', other: '交'),
  '人': CharacterParts('人', 'The whole character is the radical. Look for its left-side shape 亻 in 你.'),
  '你': CharacterParts('亻', 'Find the person radical on the left and 尔 on the right.', other: '尔'),
  '他': CharacterParts('亻', 'Compare 他 with 她. The right side stays 也 while the left changes.', other: '也'),
  '们': CharacterParts('亻', 'In this simplified form, 亻 sits beside 门.', other: '门'),
  '女': CharacterParts('女', 'Compare the full shape here with its narrower shape on the left of 好.'),
  '她': CharacterParts('女', 'The left side is 女. The right side 也 also appears in 他.', other: '也'),
  '好': CharacterParts('女', 'Look for 女 on the left and 子 on the right.', other: '子'),
  '姐': CharacterParts('女', 'Compare the horizontal lines in 且 with the crossing strokes in the right side of 妹.', other: '且'),
  '妹': CharacterParts('女', 'On the right, 未 has a shorter upper horizontal stroke and a longer lower one.', other: '未'),
  '日': CharacterParts('日', 'One horizontal line runs inside the frame. Compare 口, which has no inner line.'),
  '明': CharacterParts('日', '日 is the lookup radical. 月 is the visible part on the right.',
      other: '月', memory: 'Picture the sun and moon together to recall the two shapes.'),
  '昨': CharacterParts('日', 'The narrow 日 on the left sits beside 乍.', other: '乍'),
  '曜': CharacterParts('日', 'Look for a narrow 日 to the left of the larger 翟.', other: '翟'),
  '口': CharacterParts('口', 'The whole character is the radical. It becomes smaller on the left of 吃 and 喝.'),
  '吃': CharacterParts('口', 'Compare 口 on the left with the curved final stroke of 乞 on the right.', other: '乞'),
  '喝': CharacterParts('口', 'The small 口 is on the left. The taller right side is 曷.', other: '曷'),
  '田': CharacterParts('田', 'A vertical and a horizontal line divide the frame.',
      memory: 'Picture four small plots in a field.'),
  '男': CharacterParts('田', 'The radical 田 sits above 力. Look below the frame for the two strokes of 力.', other: '力'),
};
