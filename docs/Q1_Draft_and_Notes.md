# Question 1 — Working Draft, Rubric Mapping & Harvard References

## Question 1 Text (Body Prose)

> **Word count target:** ~270–290 words (keeps total report body comfortably under the strict 700-word maximum across Q1, Q2, and Q3).

### Draft Text

Blockchain is a decentralised, cryptographically linked ledger replicated across peer-to-peer nodes, enabling tamper-evident records and trustless value exchange without central intermediaries (Bashir, 2020). For UrbanMove Taxi Services, blockchain can transform passenger booking, driver credential verification, journey logging, and automated fare settlement via smart contracts (Baza et al., 2021). Unlike traditional centralised taxi systems—where proprietary booking apps, passenger databases, payment gateways, driver registries, and GPS tracking platforms create single points of failure, intermediary fees, and opaque dispute handling—a permissioned blockchain offers shared verifiability, cryptographic auditability, and automated escrow settlement. However, key limitations include throughput scalability, transaction (gas) costs, key-management complexity, and on-chain storage constraints.

Integrating blockchain into UrbanMove raises critical social, ethical, and legal considerations. Socially and ethically, verifiable driver licensing and transparent fare settlement strengthen passenger trust, reduce billing disputes, and lower platform commissions, though digital-wallet barriers could risk excluding non-technical or cash-reliant passengers. Conversely, public ledger transparency directly conflicts with passenger privacy: taxi operations generate highly sensitive personal and continuous GPS location data that can reveal home addresses and daily routines (Baza et al., 2021). Legally, blockchain immutability creates tension with the EU General Data Protection Regulation (GDPR) and the Irish Data Protection Act 2018—specifically data minimisation (Article 5), rectification (Article 16), and the right to erasure (Article 17)—while decentralised governance blurs data-controller accountability (Finck, 2019). Furthermore, UrbanMove must satisfy Ireland's Taxi Regulation Act 2013 and National Transport Authority (NTA) Small Public Service Vehicle (SPSV) licensing, fare, and record-keeping rules. Consequently, UrbanMove should adopt a hybrid permissioned architecture storing encrypted personal and location data off-chain, recording only cryptographic hashes and pseudonymous identifiers on-chain to balance data security, auditability, and statutory compliance.

---

## Criteria 1 (30 Marks — Excellent 70%+) Rubric Coverage

- **Purpose of Blockchain technology:** Decentralised, cryptographically linked P2P ledger with tamper-evident records and trustless exchange without central intermediaries.
- **Taxi sector applications & comparison with traditional systems:** Covers booking apps, passenger databases, payment gateways, driver registries, and GPS journey tracking, contrasting single points of failure/fees/opacity against shared verifiability, auditability, and escrow smart contracts.
- **Advantages & limitations:** Verifiability, cryptographic auditability, automated escrow vs. scalability/throughput, gas fees, key management, and on-chain storage constraints.
- **Social, ethical & legal implications:**
  - *Social/Ethical:* Passenger trust, driver licence verification, reduced disputes/commissions, accessibility risks (digital-wallet exclusion), privacy vs. transparency conflict over GPS location data.
  - *Legal/Regulatory:* GDPR (Articles 5, 16, 17; controller accountability), *Irish Data Protection Act 2018*, *Taxi Regulation Act 2013* and NTA SPSV licensing/fare/record rules, solved via hybrid off-chain encrypted storage + on-chain hashes/pseudonyms.
- **3+ Authentic Academic/Industry Sources:** Uses Bashir (2020), Baza et al. (2021, *IEEE TNSE*), and Finck (2019, European Parliament STOA), plus statutory/regulatory instruments.

---

## References (Harvard Style)

- Bashir, I. (2020) *Mastering Blockchain*. 3rd edn. Birmingham: Packt Publishing.
- Baza, M., Lasla, N., Mahmoud, M.M.E.A., Srivastava, G. and Abdallah, M. (2021) 'B-Ride: Ride Sharing With Privacy-Preservation, Trust and Fair Payment Atop Public Blockchain', *IEEE Transactions on Network Science and Engineering*, 8(2), pp. 1214–1229. doi:10.1109/TNSE.2019.2959230.
- *Data Protection Act 2018* (Ireland), No. 7 of 2018.
- Finck, M. (2019) *Blockchain and the General Data Protection Regulation: Can distributed ledgers be squared with European data protection law?* Brussels: European Parliament, Panel for the Future of Science and Technology (STOA). Available at: https://www.europarl.europa.eu/stoa/en/document/EPRS_STU(2019)634445 (Accessed: 7 December 2026).
- Regulation (EU) 2016/679 of the European Parliament and of the Council of 27 April 2016 (General Data Protection Regulation – GDPR).
- *Taxi Regulation Act 2013* (Ireland), No. 37 of 2013 (National Transport Authority – SPSV Regulatory Framework).

