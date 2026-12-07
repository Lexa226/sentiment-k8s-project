package lab.sentiment;

import java.util.*;

// Multinomial naive Bayes with Laplace smoothing.
public class SentimentModel {
    private final Map<String, Map<String, Integer>> counts = new LinkedHashMap<>();
    private final Map<String, Integer> totals = new HashMap<>();
    private final Set<String> vocabulary = new HashSet<>();

    public SentimentModel() {
        train("positive", "hello good great excellent", "love happy amazing nice", "wonderful perfect thanks best", "отлично хорошо нравится супер", "прекрасно спасибо рад доволен");
        train("negative", "bad terrible awful hate", "sad poor disappointing worst", "broken angry horrible problem", "плохо ужасно ненавижу кошмар", "отвратительно ужас проблема недоволен");
    }

    private void train(String label, String... examples) {
        Map<String, Integer> words = new HashMap<>();
        int total = 0;
        for (String example : examples) {
            for (String word : tokens(example)) {
                words.merge(word, 1, Integer::sum);
                vocabulary.add(word);
                total++;
            }
        }
        counts.put(label, words);
        totals.put(label, total);
    }

    private String[] tokens(String text) {
        return text.toLowerCase(Locale.ROOT).split("[^\\p{L}]+");
    }

    public String predict(String text) {
        double positive = score("positive", text);
        double negative = score("negative", text);
        if (Math.abs(positive - negative) < 1e-9) return "neutral";
        return positive > negative ? "positive" : "negative";
    }

    private double score(String label, String text) {
        double result = Math.log(0.5);
        for (String word : tokens(text)) {
            if (vocabulary.contains(word)) {
                int count = counts.get(label).getOrDefault(word, 0);
                result += Math.log((count + 1.0) / (totals.get(label) + vocabulary.size()));
            }
        }
        return result;
    }
}
