-- Updates the teacher note on Jeopardy question C5 (Unit 2b bank) to the
-- distribution / parameters / probability statement / probability format.
-- Safe to run more than once. Games in progress pick it up on their next refresh.
update jp_banks b
set data = jsonb_set(b.data, '{categories}', (
      select jsonb_agg(
               jsonb_set(c, '{questions}', (
                 select jsonb_agg(
                          case when q->>'id' = 'C5'
                               then jsonb_set(q, '{note}', to_jsonb(
                                 'The key uses the normal approximation: Normal, μ = 12.768, σ = 3.505, P(X > 15) ≈ 0.262. The exact binomial answer is Binomial, n = 336, p = 0.038, P(X > 15) ≈ 0.213. Decide ahead of time whether you will accept it.'::text))
                               else q end
                          order by qi)
                 from jsonb_array_elements(c->'questions') with ordinality as x(q, qi)))
             order by ci)
      from jsonb_array_elements(b.data->'categories') with ordinality as y(c, ci))),
    updated_at = now()
where b.id = 'unit2b'
returning b.id,
  (select q->>'note' from jsonb_array_elements(b.data->'categories') c,
          jsonb_array_elements(c->'questions') q where q->>'id' = 'C5') as c5_note;
