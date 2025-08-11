package jsonschemavalidator

import std.regex.Regex
import std.regex.MatchData
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class EmailValidatorTest {
    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public static func testEmailLocalhost(): Unit {
        let noLocalEmailValidator = EmailValidator.getInstance(false)
        let allowLocalEmailValidator = EmailValidator.getInstance(true)

        testEmails(
            [
                ("joe@localhost.localdomain", true),
                ("joe@localhost", true)
            ],
            emailValidator: allowLocalEmailValidator
        )

        testEmails(
            [
                ("joe@localhost.localdomain", false),
                ("joe@localhost", false)
            ],
            emailValidator: noLocalEmailValidator
        )
    }

    // cjlint-ignore -start !G.FUN.01
    @TestCase
    public static func testEmailUsername(): Unit {
        testEmails(
            [
                ("joe1blow@apache.org", true),
                ("joe$blow@apache.org", true),
                ("joe-@apache.org", true),
                ("joe_@apache.org", true),
                ("joe+@apache.org", true),
                ("joe!@apache.org", true),
                ("joe*@apache.org", true),
                ("joe'@apache.org", true),
                ("joe%45@apache.org", true),
                ("joe?@apache.org", true),
                ("joe&@apache.org", true),
                ("joe=@apache.org", true),
                ("+joe@apache.org", true),
                ("!joe@apache.org", true),
                ("*joe@apache.org", true),
                ("'joe@apache.org", true),
                ("%joe45@apache.org", true),
                ("?joe@apache.org", true),
                ("&joe@apache.org", true),
                ("=joe@apache.org", true),
                ("+@apache.org", true),
                ("!@apache.org", true),
                ("*@apache.org", true),
                ("'@apache.org", true),
                ("%@apache.org", true),
                ("?@apache.org", true),
                ("&@apache.org", true),
                ("=@apache.org", true),
                ("joe.ok@apache.org", true),
                ("\"joe.\"@apache.org", true),
                ("\".joe\"@apache.org", true),
                ("\"joe+\"@apache.org", true),
                ("\"joe@\"@apache.org", true),
                ("\"joe!\"@apache.org", true),
                ("\"joe*\"@apache.org", true),
                ("\"joe'\"@apache.org", true),
                ("\"joe(\"@apache.org", true),
                ("\"joe)\"@apache.org", true),
                ("\"joe,\"@apache.org", true),
                ("\"joe%45\"@apache.org", true),
                ("\"joe;\"@apache.org", true),
                ("\"joe?\"@apache.org", true),
                ("\"joe&\"@apache.org", true),
                ("\"joe=\"@apache.org", true),
                ("\"..\"@apache.org", true),
                ("\"john\\\"doe\"@apache.org", true),
                ("Abc\\@def@example.com", true),
                ("space\\ monkey@example.com", true),
                ("john56789.john56789.john56789.john56789.john56789.john56789.john@example.com", true),
                ("\\>escape\\\\special\\^characters\\<@example.com", true),
                ("joe.@apache.org", false),
                (".joe@apache.org", false),
                (".@apache.org", false),
                ("joe..ok@apache.org", false),
                ("..@apache.org", false),
                ("joe(@apache.org", false),
                ("joe)@apache.org", false),
                ("joe,@apache.org", false),
                ("joe;@apache.org", false),
                ("john56789.john56789.john56789.john56789.john56789.john56789.john5@example.com", false),
                ("Abc@def@example.com", false)
            ]
        )
    }
    // cjlint-ignore -end !G.FUN.01

    @TestCase
    public static func testEmailWithBogusCharacter(): Unit {
        testEmails(
            [
                ("andy.noble@\u{008f}data-workshop.com", false),
                ("andy.o'reilly@data-workshop.com", true),
                ("andy@o'reilly.data-workshop.com", false),
                ("foo+bar@i.am.not.in.us.example.com", true),
                ("foo+bar@example+3.com", false),
                ("test@%*.com", false),
                ("test@^&#.com", false)
            ]
        )
    }

    @TestCase
    public static func testEmailWithCommas(): Unit {
        testEmails(
            [
                ("joeblow@apa,che.org", false),
                ("joeblow@apache.o,rg", false),
                ("joeblow@apache,org", false)
            ]
        )
    }

    @TestCase
    public static func testEmailWithDash(): Unit {
        testEmails(
            [
                ("andy.noble@data-workshop.com", true),
                ("andy-noble@data-workshop.-com", false),
                ("andy-noble@data-workshop.c-om", false),
                ("andy-noble@data-workshop.co-m", false)
            ]
        )
    }

    @TestCase
    public static func testValidator365(): Unit {
        testEmails(
            [("Loremipsumdolorsitametconsecteturadipiscingelit.Nullavitaeligulamattisrhoncusnuncegestasmattisleo." +
                    "Donecnonsapieninmagnatristiquedictumaacturpis.Fusceorciduifacilisisutsapieneuconsequatpharetralectus." +
                    "Quisqueenimestpulvinarutquamvitaeportamattisex.Nullamquismaurisplaceratconvallisjustoquisportamauris." +
                    "Innullalacusconvalliseufringillautvenenatissitametdiam.Maecenasluctusligulascelerisquepulvinarfeugiat." +
                    "Sedmolestienullaaliquetorciluctusidpharetranislfinibus.Suspendissemalesuadatinciduntduisitametportaarcusollicitudinnec." +
                    "Donecetmassamagna.Curabitururnadiampretiumveldignissimporttitorfringillaeuneque." +
                    "Duisantetelluspharetraidtinciduntinterdummolestiesitametfelis.Utquisquamsitametantesagittisdapibusacnonodio." +
                    "Namrutrummolestiediamidmattis.Cumsociisnatoquepenatibusetmagnisdisparturientmontesnasceturridiculusmus." +
                    "Morbiposueresedmetusacconsectetur.Etiamquisipsumvitaejustotempusmaximus.Sedultriciesplaceratvolutpat." +
                    "Integerlacuslectusmaximusacornarequissagittissitametjusto." +
                    "Cumsociisnatoquepenatibusetmagnisdisparturientmontesnasceturridiculusmus.Maecenasindictumpurussedrutrumex.Nullafacilisi." +
                    "Integerfinibusfinibusmietpharetranislfaucibusvel.Maecenasegetdolorlacinialobortisjustovelullamcorpersem." +
                    "Vivamusaliquetpurusidvariusornaresapienrisusrutrumnisitinciduntmollissemnequeidmetus." +
                    "Etiamquiseleifendpurus.Nuncfelisnuncscelerisqueiddignissimnecfinibusalibero." +
                    "Nuncsemperenimnequesitamethendreritpurusfacilisisac.Maurisdapibussemperfelisdignissimgravida." +
                    "Aeneanultricesblanditnequealiquamfinibusodioscelerisqueac.Aliquamnecmassaeumaurisfaucibusfringilla." +
                    "Etiamconsequatligulanisisitametaliquamnibhtemporquis.Nuncinterdumdignissimnullaatsodalesarcusagittiseu." +
                    "Proinpharetrametusneclacuspulvinarsedvolutpatliberoornare.Sedligulanislpulvinarnonlectuseublanditfacilisisante." +
                    "Sedmollisnislalacusauctorsuscipit.Inhachabitasseplateadictumst.Phasellussitametvelittemporvenenatisfeliseuegestasrisus." +
                    "Aliquameteratsitametnibhcommodofinibus.Morbiefficiturodiovelpulvinariaculis." +
                    "Aeneantemporipsummassaaconsecteturturpisfaucibusultrices.Praesentsodalesmaurisquisportafermentum." +
                    "Etiamnisinislvenenatisvelauctorutullamcorperinjusto.Proinvelligulaerat.Phasellusvestibulumgravidamassanonfeugiat." +
                    "Maecenaspharetraeuismodmetusegetefficitur.Suspendisseamet@gmail.com", false)])
    }

    @TestCase
    public static func testValidator374(): Unit {
        testEmails([("abc@school.school", true)])
    }

    @TestCase
    public static func testValidator359(): Unit {
        testEmails([("test@.com", false)], emailValidator: EmailValidator.getInstance(false, true))
    }

    @TestCase
    public static func testValidator315(): Unit {
        testEmails(
            [
                ("me@at&t.net", false),
                ("me@att.net", true)
            ]
        )
    }

    @TestCase
    public static func testValidator293(): Unit {
        testEmails(
            [
                ("abc@abc_def.com", false),
                ("abc-@abc.com", true),
                ("abc_@abc.com", true),
                ("abc-def@abc.com", true),
                ("abc_def@abc.com", true)
            ]
        )
    }

    @TestCase
    public static func testValidator278(): Unit {
        testEmails(
            [
                ("someone@-test.com", false),
                ("someone@test-.com", false)
            ]
        )
    }

    @TestCase
    public static func testValidator235(): Unit {
        testEmails(
            [
                ("someone@xn--d1abbgf6aiiy.xn--p1ai", true),
                ("someone@президент.рф", true),
                ("someone@www.bücher.ch", true),
                ("someone@www.b\u{00fc}cher.ch", true),
                ("someone@www.\u{FFFD}.ch", false)
            ]
        )
    }

    @TestCase
    public static func testEmailWithSpaces(): Unit {
        testEmails(
            [
                ("joeblow @apache.org", false),
                ("joeblow@ apache.org", false),
                (" joeblow@apache.org", false),
                ("joeblow@apache.org ", false),
                ("joe blow@apache.org ", false),
                ("joeblow@apa che.org ", false),
                ("\"joeblow \"@apache.org", true),
                ("\" joeblow\"@apache.org", true),
                ("\" joe blow \"@apache.org", true)
            ]
        )
    }

    @TestCase
    public static func testEmailWithSlashes(): Unit {
        testEmails(
            [
                ("joe@ap/ache.org", false),
                ("joe@apac!he.org", false),
                ("joe!/blow@apache.org", true)
            ]
        )
    }

    @TestCase
    public static func testEmailWithNumericAddress(): Unit {
        testEmails(
            [
                ("someone@[216.109.118.76]", true),
                ("someone@yahoo.com", true)
            ]
        )
    }

    @TestCase
    public static func testEmailWithDotEnd(): Unit {
        testEmails([("andy.noble@data-workshop.com.", false)])
    }

    @TestCase
    public static func testEmailExtension(): Unit {
        testEmails(
            [
                ("jsmith@apache.org", true),
                ("jsmith@apache.com", true),
                ("jsmith@apache.net", true),
                ("jsmith@apache.info", true),
                ("someone@yahoo.museum", true),
                ("jsmith@apache.", false),
                ("jsmith@apache.c", false),
                ("someone@yahoo.mu-seum", false)
            ]
        )
    }

    @TestCase
    public static func testEmailAtTLD(): Unit {
        testEmails([("test@com", true)], emailValidator: EmailValidator.getInstance(false, true))
    }

    @TestCase
    public static func testEmailWithControlChars(): Unit {
        for (c in 0..32) {
            let sb = StringBuilder("foo")
            sb.append(Rune(c))
            sb.append("bar@domain.com")

            testEmails([(sb.toString(), false)])
        }

        let sb = StringBuilder("foo")
        sb.append(Rune(127))
        sb.append("bar@domain.com")
        testEmails([(sb.toString(), false)])
    }

    private static func testEmails(testData: Array<(String, Bool)>,
        emailValidator!: EmailValidator = EmailValidator.getInstance(false)) {
        for ((email, shouldBeValid) in testData) {
            @Assert(shouldBeValid, emailValidator.isValid(Option<String>.Some(email)) )
        }
    }
    // cjlint-ignore -end !G.OTH.03
}
