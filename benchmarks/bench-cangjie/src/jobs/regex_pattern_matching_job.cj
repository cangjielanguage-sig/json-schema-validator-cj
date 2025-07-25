package jsonschemavalidatorbenchmarks.jobs

import std.regex.MatchData
import std.regex.Regex


public class RegexPatternMatchingJob <: BenchmarkJob {
    
    static const USER_PATTERN = "^(\\\"(?:[^\\\"\\\\]|\\\\[\\x00-\\x7F])*\\\"|(?:[a-zA-Z0-9!#\\$%&'*+\\-/=?^_`{|}~]|\\\\[\\x00-\\x7F])+(?:\\.(?:[a-zA-Z0-9!#\\$%&'*+\\-/=?^_`{|}~]|\\\\[\\x00-\\x7F])+)*)$"
    static let USER_REGEX = Regex(USER_PATTERN)

    let testData = [
        "                                                                                                    ",
        "Loremipsumdolorsitametconsecteturadipiscingelit.Nullavitaeligulamattisrhoncusnuncegestasmattisleo." +
            "Donecnonsapieninmagnatristiquedictumaacturpis.Fusceorciduifacilisisutsapieneuconsequatpharetralectus." +
            "Quisqueenimestpulvinarutquamvitaeportamattisex.Nullamquismaurisplaceratconvallisjustoquisportamauris." +
            "Innullalacusconvalliseufringillautvenenatissitametdiam.Maecenasluctusligulascelerisquepulvinarfeugiat." +
            "Sedmolestienullaaliquetorciluctusidpharetranislfinibus.Suspendissemalesuadatinciduntduisitametportaarcusollicitudinnec." +
            "Donecetmassamagna.Curabitururnadiampretiumveldignissimporttitorfringillaeuneque.",
            "joe!/blow"
    ]

    public init() {
    }

    public override func runIteration(iteration: Int64): Unit {
        for (i in 0..testData.size) {
            let result = USER_REGEX.matches(testData[i])
            if ((i == 0 || i == 1) && result) {
                // result SHOULD BE "false" (pattern should not match !)
                throw IllegalStateException("Test data \"${testData[i]}\" should NOT match the pattern !")
            } else if (i == 2 && !result) {
                // result SHOULD BE "true" (pattern should match !)
                throw IllegalStateException("Test data \"${testData[i]}\" should match the pattern !")
            }
        }
    }
}