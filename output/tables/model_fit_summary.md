# Model fit summary (written by scripts/08_models.R)

Predictors in both models: south_bay, outlet_nearby, days_since_rain, rain_prev_3d_in, month (compared with January).
Rows used: 14,643 of 14,643; rows left out for missing values: 0.

## Model 1: log10_bacteria

```
predicted log10_bacteria = 2.8628 + 1.2478 x south_bay + 0.0233 x outlet_nearby - 0.0008 x days_since_rain + 0.5617 x rain_prev_3d_in + 0.0702 x monthFeb + 0.0584 x monthMar + 0.0637 x monthApr + 0.1119 x monthMay - 0.0085 x monthJun - 0.0456 x monthJul - 0.0124 x monthAug - 0.1407 x monthSep - 0.2783 x monthOct - 0.2135 x monthNov - 0.1886 x monthDec
  (month terms are 1 for that month and 0 otherwise; January has none of them)
```

R-squared 0.3819; RMSE 0.7790 log10 units; 14,643 rows.

## Model 2: exceeds_1413 (linear probability model)

```
predicted probability above 1,413 = 0.2384 + 0.6063 x south_bay - 0.0090 x outlet_nearby - 0.0003 x days_since_rain + 0.2672 x rain_prev_3d_in + 0.0602 x monthFeb + 0.0782 x monthMar + 0.0445 x monthApr - 0.0038 x monthMay - 0.0251 x monthJun - 0.0293 x monthJul + 0.0095 x monthAug - 0.0953 x monthSep - 0.1181 x monthOct - 0.0558 x monthNov - 0.0313 x monthDec
  (month terms are 1 for that month and 0 otherwise; January has none of them)
```

R-squared 0.3681; predicted probability from 0.0390 to 1.1306; 0 below 0 and 16 above 1 (0.1% of 14,643).
Cutoff 0.5: 80.2% classified correctly vs 57.4% by always guessing the more common category.
Predicted above & actually above: 7417; predicted above & actually at or below: 1913; predicted at or below & actually above: 989; predicted at or below & actually at or below: 4324.
