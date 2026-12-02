-- Motor insurance claims | 04  Export for Tableau Public
COPY (SELECT * FROM v_segment_rating)     TO 'data/processed/segment_rating.csv'   (HEADER, DELIMITER ',');
COPY (SELECT * FROM v_age_x_bonus)        TO 'data/processed/age_x_bonus.csv'      (HEADER, DELIMITER ',');
COPY (SELECT * FROM v_underpriced_top10)  TO 'data/processed/underpriced_top10.csv'(HEADER, DELIMITER ',');
COPY (SELECT * FROM v_large_loss)         TO 'data/processed/large_loss.csv'       (HEADER, DELIMITER ',');
COPY dq_results                           TO 'data/processed/dq_results.csv'       (HEADER, DELIMITER ',');
