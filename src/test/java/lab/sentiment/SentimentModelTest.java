package lab.sentiment;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

class SentimentModelTest {
    private final SentimentModel model = new SentimentModel();
    @Test void positive() { assertEquals("positive", model.predict("hello great")); }
    @Test void negative() { assertEquals("negative", model.predict("terrible problem")); }
    @Test void neutral() { assertEquals("neutral", model.predict("table 123")); }
    @Test void russian() { assertEquals("positive", model.predict("Очень хорошо")); }
    @Test void mixed() { assertEquals("neutral", model.predict("good bad")); }
}
