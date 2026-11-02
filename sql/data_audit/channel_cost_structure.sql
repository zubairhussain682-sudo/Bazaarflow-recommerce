-- Familiarization: per-channel cost level, landed-cost spread, and acq<->refurb correlation
-- (resolves whether sourcing channel is a level lever, a risk lever, or both)
SELECT
  source_channel,
  COUNT(*) AS n,
  ROUND(AVG(acquisition_cost), 0) AS mean_acq,
  ROUND(AVG(refurb_cost), 0) AS mean_refurb,
  ROUND(AVG(acquisition_cost + refurb_cost), 0) AS mean_landed,
  ROUND(STDDEV_POP(acquisition_cost + refurb_cost), 0) AS sd_landed,
  ROUND(
    (AVG(acquisition_cost * refurb_cost) - AVG(acquisition_cost) * AVG(refurb_cost))
    / NULLIF(STDDEV_POP(acquisition_cost) * STDDEV_POP(refurb_cost), 0)
  , 3) AS corr_acq_refurb
FROM units
GROUP BY source_channel
ORDER BY mean_acq DESC;
