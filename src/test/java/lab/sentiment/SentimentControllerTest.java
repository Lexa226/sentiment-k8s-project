package lab.sentiment;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.test.web.servlet.MockMvc;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(SentimentController.class)
class SentimentControllerTest {
    @Autowired MockMvc mvc;
    @Test void api() throws Exception {
        mvc.perform(get("/api/sentiment").param("text", "hello"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.sentiment").value("positive"));
    }
    @Test void empty() throws Exception {
        mvc.perform(get("/api/sentiment").param("text", " ")).andExpect(status().isBadRequest());
    }
}
