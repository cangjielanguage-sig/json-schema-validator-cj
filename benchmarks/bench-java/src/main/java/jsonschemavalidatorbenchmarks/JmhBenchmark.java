package jsonschemavalidatorbenchmarks;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.networknt.schema.JsonSchema;
import com.networknt.schema.JsonSchemaFactory;
import com.networknt.schema.SpecVersion.VersionFlag;
import com.networknt.schema.ValidationMessage;
import jsonschemavalidatorbenchmarks.jobs.SchemaValidationJob;
import org.openjdk.jmh.annotations.Benchmark;
import org.openjdk.jmh.annotations.BenchmarkMode;
import org.openjdk.jmh.annotations.Fork;
import org.openjdk.jmh.annotations.Measurement;
import org.openjdk.jmh.annotations.Mode;
import org.openjdk.jmh.annotations.Scope;
import org.openjdk.jmh.annotations.State;
import org.openjdk.jmh.annotations.Warmup;
import org.openjdk.jmh.profile.GCProfiler;
import org.openjdk.jmh.runner.Runner;
import org.openjdk.jmh.runner.RunnerException;
import org.openjdk.jmh.runner.options.Options;
import org.openjdk.jmh.runner.options.OptionsBuilder;

import java.io.IOException;
import java.util.Map;
import java.util.Set;


public class JmhBenchmark {

    @State(Scope.Thread)
    public static class BenchmarkState {

        private final JsonSchemaFactory factory = JsonSchemaFactory.getInstance(VersionFlag.V4);
        public JsonSchema SCHEMA;
        public Map<String, JsonNode> googleSchemas;

        public BenchmarkState() {
            try {
                SCHEMA = factory.getSchema(SchemaValidationJob.class.getResourceAsStream("/schema-draft4.json"));
                ObjectMapper mapper = new ObjectMapper();
                final JsonNode googleAPI = mapper.readTree(SchemaValidationJob.class.getResourceAsStream("/perftest.json"));
                googleSchemas = mapper.convertValue(googleAPI.get("schemas"), new TypeReference<Map<String, JsonNode>>() {
                });
            } catch (IOException ioe) {
                System.err.println(ioe);
            }
        }
    }

    @BenchmarkMode(Mode.Throughput)
    @Fork(2)
    @Warmup(iterations = 5, time = 5)
    @Measurement(iterations = 5, time = 5)
    @Benchmark
    public void testValidate(BenchmarkState state) {
        doValidate(state.SCHEMA, state.googleSchemas);
    }

    private void doValidate(JsonSchema schema,  Map<String, JsonNode> schemas) {
        String name;
        JsonNode value;
        Set<ValidationMessage> errors;
        for (final Map.Entry<String, JsonNode> entry: schemas.entrySet()) {
            name = entry.getKey();
            value = entry.getValue();
            errors = schema.validate(value);
            if (errors.size() > 0) {
                String errMsg = "ERROR: schema " + name + " did not validate";
                System.err.println(errMsg);
                System.err.println(errors);
                throw new IllegalStateException(errMsg);
            }
        }
    }

    public static void main(String[] args) throws RunnerException {
        Options opt = new OptionsBuilder()
                .include(JmhBenchmark.class.getSimpleName())
                .addProfiler(GCProfiler.class)
                .build();

        new Runner(opt).run();
    }
}
