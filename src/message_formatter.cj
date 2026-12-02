package jsonschemavalidator

type MessageFormatter = (Array<ToString>) -> String

/**
 * 以参数序替换模板中的 {0} {1} ... 占位（对齐上游 MessageFormat 语义）。
 *
 * 单趟扫描实现：此前按 {0}→{1} 顺序逐个 String.replace，若某个实参文本
 * 本身含 "{1}"，会被后续轮次二次替换（实例数据可控时错误文案串味）。
 * 改为逐字节扫描模板原文，每个占位符只匹配一次；超出实参个数的占位符
 * 与上游 MessageFormat 一致地原样保留。
 */
func formatMessageTemplate(template: String, args: Array<ToString>): String {
    let sb = StringBuilder()
    let len = template.size
    var segStart = 0
    var i = 0
    while (i < len) {
        if (template[i] == b'{') {
            var j = i + 1
            var num: Int64 = 0
            var digits = 0
            // num 一旦超过实参个数就不再累积，避免超长占位符整数溢出；
            // 此时占位符必然按字面保留，与上游一致
            while (j < len && template[j] >= b'0' && template[j] <= b'9') {
                if (num <= args.size) {
                    num = num * 10 + Int64(template[j] - b'0')
                    digits++
                }
                j++
            }
            if (digits > 0 && j < len && template[j] == b'}' && num < args.size) {
                if (segStart < i) {
                    sb.append(template[segStart..i])
                }
                sb.append(args[num].toString())
                i = j + 1
                segStart = i
                continue
            }
        }
        i++
    }
    if (segStart < len) {
        sb.append(template[segStart..len])
    }
    return sb.toString()
}
