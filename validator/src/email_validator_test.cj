package jsonschemavalidator

import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.assertCaughtUnexpectedE
import std.unittest.fail
import std.unittest.testmacro.Assert
import std.unittest.testmacro.AssertThrows
import std.unittest.testmacro.Fail
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase

@Test
public class EmailValidatorTest {
    // cjlint-ignore -start !G.OTH.03
    @TestCase
    public static func testLocalDomainsAllowedVsDisallowed(): Unit {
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
    public static func testLocalPartAtextAndQuotedVariants(): Unit {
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
                ("\"joe@example.com", false),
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
                ("Abc@def@example.com", false),
                // Unquoted local with trailing backslash before '@' → invalid (incomplete escape)
                ("abc\\@example.com", false),
                // Quoted local ending with an escape before closing quote → invalid
                ("\"abc\\\"@example.com", false),
                // Quoted local containing unescaped quote inside → invalid
                ("\"abc\"def\"@example.com", false)
            ]
        )
    }
    // cjlint-ignore -end !G.FUN.01

    @TestCase
    public static func testDomainWithBogusCharacters(): Unit {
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
    public static func testDomainWithCommasIsInvalid(): Unit {
        testEmails(
            [
                ("joeblow@apa,che.org", false),
                ("joeblow@apache.o,rg", false),
                ("joeblow@apache,org", false)
            ]
        )
    }

    @TestCase
    public static func testDomainHyphenPlacement(): Unit {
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
    public static func testEmailLengthLimits(): Unit {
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
    public static func testDomainSymbolsAmpersandAndValidFallback(): Unit {
        testEmails(
            [
                ("me@at&t.net", false),
                ("me@att.net", true)
            ]
        )
    }

    @TestCase
    public static func testDomainUnderscoreInvalidAndLocalPartUnderscoreValid(): Unit {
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
    public static func testDomainLeadingOrTrailingHyphenInLabel(): Unit {
        testEmails(
            [
                ("someone@-test.com", false),
                ("someone@test-.com", false)
            ]
        )
    }

    @TestCase
    public static func testInternationalizedDomains(): Unit {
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
    public static func testCommonTldsAndFormats(): Unit {
        testEmails([("abc@school.school", true)])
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
    public static func testWhitespaceAndQuotedLocalPart(): Unit {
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
    public static func testLocalPartWithSlashesAndExclamations(): Unit {
        testEmails(
            [
                ("joe@ap/ache.org", false),
                ("joe@apac!he.org", false),
                ("joe!/blow@apache.org", true)
            ]
        )
    }

    @TestCase
    public static func testDomainLiteralIpv4(): Unit {
        testEmails(
            [
                ("someone@[216.109.118.76]", true),
                ("someone@yahoo.com", true)
            ]
        )
    }

    @TestCase
    public static func testEmailEndingWithDot(): Unit {
        testEmails([("andy.noble@data-workshop.com.", false)])
    }

    @TestCase
    public static func testBareTldAllowedWhenEnabled(): Unit {
        testEmails([("test@com", true)], emailValidator: EmailValidator.getInstance(false, true))
        testEmails([("test@.com", false)], emailValidator: EmailValidator.getInstance(false, true))
    }

    @TestCase
    public static func testControlCharactersInAddress(): Unit {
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

    @TestCase
    public static func testAllowLocalAndTldTogether(): Unit {
        let validator = EmailValidator.getInstance(true, true)
        testEmails([("test@com", true)], emailValidator: validator)
        testEmails([("joe@localhost", true)], emailValidator: validator)
    }

    @TestCase
    public static func testDefaultGetInstanceCoversNoArgOverload(): Unit {
        let validator = EmailValidator.getInstance()
        @Assert(true, validator.isValid("user@example.org"))
        @Assert(false, validator.isValid("plainaddress"))
    }

    @TestCase
    public static func testEmptyLocalPartIsInvalid(): Unit {
        // Ensures empty local-part like "@example.com" is rejected at structure level
        let validator = EmailValidator.getInstance()
        @Assert(false, validator.isValid("@example.com"))
    }

    @TestCase
    public static func testIsValidReturnsFalseOnNone(): Unit {
        let validator = EmailValidator.getInstance(false)
        @Assert(false, validator.isValid(Option<String>.None))
    }

    @TestCase
    public static func testSingleArgConstructorDefaultAllowTldFalse(): Unit {
        // Single-arg constructor sets allowTld=false; with allowLocal=false, bare TLD must be rejected
        let validator = EmailValidator(false)
        @Assert(false, validator.isValid("user@com"))
        @Assert(true, validator.isValid("user@example.com"))
    }

    @TestCase
    public static func testConstructorWithDomainValidatorMismatchThrows(): Unit {
        let domainValidator = DomainValidator.getInstance(true)
        @AssertThrows[IllegalArgumentException]({
            EmailValidator(false, false, domainValidator)
        })
    }

    @TestCase
    public static func testConstructorWithDomainValidatorSuccess(): Unit {
        let domainValidator = DomainValidator.getInstance(true)
        let validator = EmailValidator(true, true, domainValidator)
        @Assert(true, validator.isValid("user@localhost"))
        @Assert(true, validator.isValid("user@com"))
    }

    private static func testEmails(testData: Array<(String, Bool)>,
        emailValidator!: EmailValidator = EmailValidator.getInstance()) {
        for ((email, shouldBeValid) in testData) {
            @Assert(shouldBeValid, emailValidator.isValid(email))
        }
    }
    // cjlint-ignore -end !G.OTH.03
}
