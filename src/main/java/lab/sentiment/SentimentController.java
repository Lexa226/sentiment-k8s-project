package lab.sentiment;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class SentimentController {
    private final SentimentModel model = new SentimentModel();

    @GetMapping("/sentiment")
    public ResponseEntity<Map<String, String>> sentiment(@RequestParam String text) {
        if (text.isBlank() || text.length() > 4096) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(Map.of("error", "Text must contain 1-4096 characters"));
        }
        String pod = System.getenv().getOrDefault("HOSTNAME", "local");
        return ResponseEntity.ok().header("X-Pod-Name", pod)
                .body(Map.of("sentiment", model.predict(text)));
    }
}
