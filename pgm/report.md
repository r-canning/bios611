## IPEDS - In vs. Out-of-State Enrollment.

I have attended two universities in my academic career, both of which are not located in the state I lived in at the time I applied. I grew up in Washington, moved to Utah for my undergrad, and just recently moved to North Carolina for grad school. I've considered my reasons for picking the institutions I did and compared them to anecdotes I'd collected from peers at both schools. I'm intersted to see if there are any non-anecdotal patterns that drive incoming college freshman to pick a school outside of their home state.

To explore this question, I used data from the Integrated Postsecondary Education Data System (IPEDS), which contains institution-level information from colleges and universities about enrollment, admissions, costs, financial aid, academics, and student outcomes. I've selected data from the 2024-2025 school year.

Institution inclusion criteria consisted of:

- Main Campus

- Currently Operating

- Carnegie Classification: 4-year university

Exclusions:

- Distance-only

- Institutions with \>10% missing data

- Institutions with \<100 enrollment in 2024.

Resulting in 1316 institutions included for analysis.

```{r}
kable(summary(ipeds$out_state_pct_domestic), format = "latex", booktabs = TRUE, caption = NULL, longtable = TRUE, digits = 3)
```
