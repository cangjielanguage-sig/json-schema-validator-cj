package jsonschemavalidatorbenchmarks.jobs;

import org.apache.commons.validator.routines.DomainValidator;

public class DomainValidatorJob implements BenchmarkJob {

    private static final Object[][] INTERNET_CASES = {
            {"example.com", true},
            {"президент.рф", true},
            {"xn--d1abbgf6aiiy.xn--p1ai", true},
            {"www.xn--bcher-kva.ch", true},
            {" apache.org ", false},
            {"http://www.apache.org", false},
            {"-testdomain.name", false},
            {"91-.ch", false},
            {"", false},
            {null, false}
    };

    private static final Object[][] LOCAL_CASES = {
            {"localhost", true},
            {"localhost.localdomain", true},
            {"machinename", true},
            {"apache.org", true},
            {" apache.org ", false}
    };

    private static final Object[][] GENERIC_TLDS = {
            {".com", true},
            {".name", true},
            {".us", false},
            {".internal", false}
    };

    private static final Object[][] COUNTRY_TLDS = {
            {".uk", true},
            {".de", true},
            {".org", false},
            {".zz", false}
    };

    private static final Object[][] INFRASTRUCTURE_TLDS = {
            {".arpa", true},
            {".ARPA", true},
            {".com", false}
    };
    private static final Object[][] LOCAL_TLDS = {
            {".localhost", true},
            {".localdomain", true},
            {".local", false},
            {".example", false}
    };

    private final DomainValidator internetValidator = DomainValidator.getInstance(false);
    private final DomainValidator localValidator = DomainValidator.getInstance(true);
    private int validationCount;

    @Override
    public void runIteration() {
        validationCount = 0;
        validateInternetDomains();
        validateLocalDomains();
        validateTopLevelDomains();
    }

    private void validateInternetDomains() {
        for (Object[] entry : INTERNET_CASES) {
            String domain = (String) entry[0];
            boolean expected = (boolean) entry[1];
            boolean actual = internetValidator.isValid(domain);
            validationCount++;
            if (actual != expected) {
                throw new IllegalStateException("Unexpected result for domain '" + domain + "': expected " + expected + ", got " + actual);
            }
        }
    }

    private void validateLocalDomains() {
        for (Object[] entry : LOCAL_CASES) {
            String domain = (String) entry[0];
            boolean expected = (boolean) entry[1];
            boolean actual = localValidator.isValid(domain);
            if (actual != expected) {
                throw new IllegalStateException("Unexpected local-domain result for '" + domain + "': expected " + expected + ", got " + actual);
            }
        }
    }

    private void validateTopLevelDomains() {
        checkTlds(GENERIC_TLDS, internetValidator::isValidGenericTld, "generic");
        checkTlds(COUNTRY_TLDS, internetValidator::isValidCountryCodeTld, "country");
        checkTlds(INFRASTRUCTURE_TLDS, internetValidator::isValidInfrastructureTld, "infrastructure");
        checkTlds(LOCAL_TLDS, localValidator::isValidLocalTld, "local");
    }

    private void checkTlds(Object[][] cases, TldPredicate predicate, String label) {
        for (Object[] entry : cases) {
            String tld = (String) entry[0];
            boolean expected = (boolean) entry[1];
            boolean actual = predicate.test(tld);
            validationCount++;
            if (actual != expected) {
                throw new IllegalStateException("Unexpected " + label + " TLD result for '" + tld + "': expected " + expected + ", got " + actual);
            }
        }
    }

    public int getValidationCount() {
        return validationCount;
    }

    @FunctionalInterface
    private interface TldPredicate {
        boolean test(String value);
    }
}
