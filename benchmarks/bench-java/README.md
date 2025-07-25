# JSON Schema Validator Benchmark (Java)

This is a Java-based benchmark project that uses the NetworkNT JSON Schema Validator library to validate JSON data against JSON schemas.

## Dependencies

- **com.networknt:json-schema-validator:1.5.8** - JSON Schema validation library
- **JUnit 5** - For testing (included but not used in main example)

## Project Structure

```
bench-java/
├── build.gradle                 # Gradle build configuration
├── gradlew                      # Gradle wrapper script (Unix/Linux)
├── gradle/wrapper/              # Gradle wrapper files
├── src/
│   ├── main/java/
│   │   └── jsonschemavalidatorbenchmarks.Main.java           # jsonschemavalidatorbenchmarks.Main application class
│   └── test/java/              # Test classes (empty)
└── README.md                   # This file
```

## Building and Running

### Prerequisites
- Java 11 or higher
- No need to install Gradle (uses Gradle wrapper)

### Commands

**Build the project:**
```bash
./gradlew build
```

**Run the application:**
```bash
./gradlew run
```

**Clean build artifacts:**
```bash
./gradlew clean
```