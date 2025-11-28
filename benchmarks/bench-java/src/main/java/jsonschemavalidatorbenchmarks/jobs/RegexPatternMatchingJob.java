package jsonschemavalidatorbenchmarks.jobs;

import java.util.regex.Pattern;


public class RegexPatternMatchingJob implements BenchmarkJob {

    private static final String USER_PATTERN = "^(\\\"(?:[^\\\"\\\\]|\\\\[\\x00-\\x7F])*\\\"|(?:[a-zA-Z0-9!#\\$%&'*+\\-/=?^_`{|}~]|\\\\[\\x00-\\x7F])+(?:\\.(?:[a-zA-Z0-9!#\\$%&'*+\\-/=?^_`{|}~]|\\\\[\\x00-\\x7F])+)*)$";
    private static final Pattern USER_REGEX = Pattern.compile(USER_PATTERN);

    private String[] testData = new String[]{
            "                                                                                                    ",
            "Loremipsumdolorsitametconsecteturadipiscingelit.Nullavitaeligulamattisrhoncusnuncegestasmattisleo." +
                    "Donecnonsapieninmagnatristiquedictumaacturpis.Fusceorciduifacilisisutsapieneuconsequatpharetralectus." +
                    "Quisqueenimestpulvinarutquamvitaeportamattisex.Nullamquismaurisplaceratconvallisjustoquisportamauris." +
                    "Innullalacusconvalliseufringillautvenenatissitametdiam.Maecenasluctusligulascelerisquepulvinarfeugiat." +
                    "Sedmolestienullaaliquetorciluctusidpharetranislfinibus.Suspendissemalesuadatinciduntduisitametportaarcusollicitudinnec." +
                    "Donecetmassamagna.Curabitururnadiampretiumveldignissimporttitorfringillaeuneque.",
            "joe!/blow"
    };

    public RegexPatternMatchingJob() {
    }

    private int matchCount;

    @Override
    public void runIteration() {
        matchCount = 0;
        for (int i = 0; i < testData.length; i++) {
            boolean result = USER_REGEX.matcher(testData[i]).matches();
            if (result) {
                matchCount++;
            }
            if ((i == 0 || i == 1) && result) {
                // result SHOULD BE "false" (pattern should not match !)
                throw new IllegalStateException("Test data at index <" + i + "> should NOT match the pattern !");
            } else if (i == 2 && !result) {
                // result SHOULD BE "true" (pattern should match !)
                throw new IllegalStateException("Test data at index <" + i + "> should match the pattern !");
            }
        }
    }

    public int getMatchCount() {
        return matchCount;
    }
}
