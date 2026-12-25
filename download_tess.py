import lightkurve as lk

# Search for Pi Mensae, TESS Sector 1
search = lk.search_lightcurve(
    "TIC 261136679",
    mission="TESS",
    author="SPOC",
    exptime=120,
    sector=1
)

print(search)

# Download the light curve
lc = search.download()

# Extract time and corrected brightness
lc = lc.remove_nans()
time = lc.time.value
flux = lc["pdcsap_flux"].value

# Save as CSV
import pandas as pd

df = pd.DataFrame({
    "Time": time,
    "Flux": flux
})

df.to_csv("pi_mensae_sector1.csv", index=False)

print("Download complete!")
print(df.head())