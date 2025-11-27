package jsonschemavalidatorbenchmarks.jobs;

import java.util.Arrays;
import java.util.List;

import com.networknt.org.apache.commons.validator.routines.InetAddressValidator;


public class InetAddressValidatorJob implements BenchmarkJob {

    private List<String> validIpAddresses = Arrays.asList(
            "24.25.231.12",
            "229.35.159.6",
            "248.85.24.92",
            "2001:0000:1234:0000:0000:C1C0:ABCD:0876",
            "3ffe:0b00:0000:0000:0001:0000:0000:000a",
            "FF02:0000:0000:0000:0000:0000:0000:0001"
    );

    private List<String> invalidIpAddresses = Arrays.asList(
            "154.123.441.123",
            "201.543.23.11",
            "231.54.11.987",
            "11112222:3333:4444:5555:6666:7777:8888",
            "1111:22223333:4444:5555:6666:7777:8888",
            "1111:2222:33334444:5555:6666:7777:8888"
    );

    private int validationCount;

    public InetAddressValidatorJob() {
    }

    @Override
    public void runIteration() {
        validationCount = 0;
        for (String validAddress : validIpAddresses) {
            if (!InetAddressValidator.getInstance().isValid(validAddress)) {
                throw new RuntimeException("InetAddressValidator failed to validate correctly IP address (must be valid): " + validAddress);
            }
            validationCount++;
        }

        for (String invalidAddress : invalidIpAddresses) {
            if (InetAddressValidator.getInstance().isValid(invalidAddress)) {
                throw new RuntimeException("InetAddressValidator failed to validate correctly IP address (must be non-valid): " + invalidAddress);
            }
            validationCount++;
        }
    }

    public int getValidationCount() {
        return validationCount;
    }
}
