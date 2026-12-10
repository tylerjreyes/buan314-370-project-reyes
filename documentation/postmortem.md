# Postmortem: the AI assistant as a partner

_Written by Tyler Reyes, in my own words. Evidence: documentation/postmortem_evidence.md and documentation/prompt_log.md. Claude supplied a task-by-task summary of the record on request (2026-12-10); the ratings and all text below are mine._

## Overall assessment (Tyler, 2026-12-10)

Overall, I think Claude has been a strong partner throughout this project, but there were definitely times when it needed more supervision than I expected. It did a really good job organizing the project, writing R scripts, cleaning the data, creating visualizations, and keeping track of everything we completed. It also helped me better understand some of the statistical concepts and how to interpret the results of my models.

However, there were several times when I had to correct Claude, rerun scripts, or ask it to explain something further. Some of the mistakes, such as the incorrect beach rankings, carried over into later parts of the project. I appreciated that Claude acknowledged its mistakes and corrected them, but it also showed me why I cannot always take its responses at face value.

One of my biggest takeaways is that using AI does not eliminate the need to understand the material yourself. Instead of spending most of my time writing code, I spent more time directing the analysis, checking results, making decisions, and interpreting the findings. Claude saved me a significant amount of time throughout this project, but without my supervision, several mistakes could have ended up in the final submission.

Overall, I would rate Claude around an 8 out of 10 for this project. It was extremely useful and made the project much more manageable, but there is still room for improvement in its accuracy, efficiency, and ability to check its own work before moving forward.

## Task table

Ratings: strong partner / useful with supervision / left more to be desired.

| # | Task | Rating | Evidence and my contribution |
|---|---|---|---|
| 1 | Brainstorming | Strong partner | On November 18, Claude helped me explore different project ideas related to surfing and golf. After I asked it to further evaluate the surfing idea, it found a previous UCLA study and identified the 2022 change in bacteria testing methods, which helped me decide on my final topic. |
| 2 | Problem statements | Useful with supervision | It took five drafts to finalize my problem statements, and some important details were lost between drafts. I wrote the statements and adjusted the scope based on the available data. |
| 3 | Searching for data | Useful with supervision | Claude identified six potential data sources, but one of the links did not work. I caught the broken link and checked the licensing information myself. |
| 4 | Data viability | Strong partner | When the rainfall correlations came back weaker than expected, Claude suggested separating the South Bay from the rest of the county. I approved this change, which ended up being one of the most important decisions in the project. |
| 5 | Data and provenance | Useful with supervision | Claude created the download script and checksums but could not verify several pieces of information. I found the original sources and supplied the missing information. |
| 6 | Cleaning | Useful with supervision | Claude developed an organized cleaning process, but the validation script initially failed, and it incorrectly reported 34 tests instead of 33. I approved the cleaning decisions and caught the incorrect test count. |
| 7 | Codebook | Useful with supervision | On December 2, Claude created a codebook covering all 22 variables, but five entries contained undocumented information that still needed to be addressed. My earlier cleaning decisions helped establish the variables included in the codebook, although I did not independently identify the undocumented entries. |
| 8 | Exploration | Useful with supervision | Claude helped identify important relationships in the data, but it incorrectly identified the beaches with the lowest exceedance rates. I provided my expectations and interpretations and noticed the missing heat map. |
| 9 | Visualizations | Left more to be desired | On December 7, the color-blind accessibility check failed, requiring Claude to adjust the colors. Several other formatting issues also required corrections, and I had to rerun scripts, provide R warnings, and decide which findings were most important to include in the final visualizations. |
| 10 | Interactive HTML | Strong partner | Claude created an interactive report that passed its audit with no mismatched numbers or outside loads. I approved the design and published it through GitHub Pages. |
| 11 | Regression models | Strong partner | On December 9, Claude identified that the third prediction scenario did not match any actual observations in the dataset. I approved changing the scenario to 112 days without rainfall, which resulted in 607 similar observations. Claude also helped me understand the model results while allowing me to develop my own interpretations. |
| 12 | Version control | Strong partner | On November 30, I asked Claude how to upload my project files to GitHub because I was unfamiliar with the process. Claude helped me understand how to use GitHub Desktop, and I was responsible for publishing the repository and pushing updates throughout the project. |
| 13 | Replication package | Left more to be desired | The replication process failed twice, including when the master script attempted to access data before downloading it. I ran the scripts, reported the errors, and corrected how the runtime was measured. |
| 14 | LaTeX report | Useful with supervision | Claude helped format the final report, but the initial compilation had errors and formatting issues. I reviewed the content, revised the beach-ranking sentence after Claude's audit, and confirmed the final compilation. |
| 15 | Presentation | Not done | The presentation was no longer required for the project. |

## Six short answers

### 1. Where was AI the strongest partner?

I think Claude was the strongest partner during brainstorming, data viability, and the development of the regression models. During brainstorming, it helped me combine my interest in surfing with a business analytics problem that had enough publicly available data. One of its most valuable contributions was suggesting that I separate the South Bay from the rest of San Diego County after the initial rainfall correlations came back weaker than expected. This ended up being one of the most important findings in my entire project. Claude also helped me understand my regression models by breaking down the coefficients, probabilities, and accuracy into terms that were easier to understand and interpret.

### 2. Where did AI leave the most to be desired, and what was the cost?

I think Claude left the most to be desired during the visualization and replication stages. There were several times when I had to rerun scripts because figure titles were cut off, labels overlapped, or other formatting issues occurred. The replication package also failed twice, which required additional troubleshooting before I could confirm that the entire project was reproducible. Another issue was that Claude provided incorrect information about which beaches had the lowest exceedance rates, and that mistake carried over into my report. The main cost of these mistakes was the additional time spent going back to earlier parts of the project and checking work that I thought was already completed.

### 3. Describe a mistake you caught and one you nearly missed.

One mistake I caught was on December 7, when Claude told me there were 34 validation tests, even though there were only 33. Although this was a relatively small mistake, it made me realize that I needed to pay attention to the actual outputs rather than just rely on Claude's summaries. Another mistake I nearly missed was the incorrect ranking of beaches with the lowest bacteria exceedance rates. I had already included those numbers in my report before Claude caught the error during its final number audit. This showed me how easily an error made early in the project can carry over into later stages.

### 4. How did your prompting change throughout the project?

At the beginning of the project, my prompts were generally more open-ended because I was unfamiliar with some of the tools and processes. For example, I asked, "how do I download them into github or whatever the directions want." As I became more comfortable with the project, I started giving more specific instructions and making more decisions myself. Later in the project, I confirmed that the third prediction scenario should use 112 days without rainfall so that it better represented actual observations in the dataset. I became more comfortable questioning Claude's results and understanding why certain changes needed to be made rather than simply following its instructions.

### 5. What could you do independently, and what could you not?

I believe I could independently develop the business problem, determine which variables were important, interpret the results, and make recommendations based on the findings. These were areas where my understanding of business analytics was more important than my ability to write code. However, I would have struggled to independently write all the R scripts, create the interactive HTML report, and format the final report using LaTeX, especially within the same amount of time. One of my biggest takeaways is that AI does not eliminate the need to understand the material yourself. Instead, it allowed me to spend more time directing the analysis, making decisions, and interpreting the results rather than writing every line of code.

### 6. What advice would you give a student taking this course next semester?

I would recommend choosing a topic that you are genuinely interested in because it makes the project much more enjoyable and gives you a better understanding of the problem you are trying to solve. I would also recommend checking AI's work throughout the project rather than waiting until the end, because small mistakes can carry over into multiple parts of the analysis. Finally, use AI as a partner to help you understand the material rather than simply having it complete the project for you.
