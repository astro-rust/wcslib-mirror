#include <math.h>
#include <time.h>
#include <stdio.h>
#include <stdlib.h>


int sundazel(char mode, double azel, double longitude, double latitude,
  int year, int month, int day,
  double *ra, double *dec, double *eot, double *utc, double *elaz);

const double lng = +151.18130;
const double lat =  -33.85865;
const double tz  =  +10.0;
const double el0 = -0.833;

char usage[] =
"Usage: sundazel [option] [yyyymmdd]\n"
"\n"
"sundazel computes the time (AEST, without DST correction) of the Sun's\n"
"passage through the specified azimuth or elevation, rising or setting,\n"
"for 7 Sorrie St, Balmain on the specified date (default today).\n"
"Also printed is the complementary elevation or azimuth, in degrees.\n"
"\n"
"Options:\n"
"  -a <az>      Solar azimuth (deg).\n"
"  -r <el>      Solar elevation, rising  (deg).\n"
"  -s <el>      Solar elevation, setting (deg).\n"
"  -v           Also print the Sun's right ascension and declination (deg),\n"
"               and the Equation of Time (min).\n"
"\n"
"If no options are specified, the default is to calculate sunset below\n"
"elevation -0.833 deg, which accounts for atmospheric refraction.\n"
"If more than one option is specified, only the last is effective.\n";

int main(int argc, char **argv)

{
  char   mode = 's';
  int    date = 0, i, iy, im, id, verbose = 0;
  double azel = el0;
  time_t tloc;
  struct tm tmval;

  // Parse options.
  for (i = 1; i < argc && argv[i][0] == '-'; i++) {
    if (!argv[i][1]) break;

    switch (argv[i][1]) {
    case 'a':
    case 'r':
    case 's':
      mode = argv[i][1];

      if (++i < argc) {
        // Set the solar azimuth or elevation.
        azel = atof(argv[i]);

      } else {
        fprintf(stderr, "%s", usage);
        return 1;
      }
      break;

    case 'v':
      verbose = 1;

    default:
      fprintf(stderr, "%s", usage);
      return 1;
    }
  }

  if (i < argc) {
    date = atoi(argv[i]);

    if (++i < argc) {
      fprintf(stderr, "%s", usage);
      return 1;
    }
  }

  // Get the year, month, and day.
  if (date) {
    iy = date/10000;
    im = (date/100)%100;
    id = date%100;
  } else {
    // No date given, use today's date.
    time(&tloc);
    localtime_r(&tloc, &tmval);
    iy = tmval.tm_year + 1900;
    im = tmval.tm_mon + 1;
    id = tmval.tm_mday;
  }

  double ra, dec, eot, utc, elaz;
  if (sundazel(mode, azel, lng, lat, iy, im, id, &ra, &dec, &eot, &utc,
               &elaz)) {
    printf("The Sun does not attain the requested %s on %d-%02d-%02d.\n",
           (mode=='a')?"azimuth":"elevation", iy, im, id);

  } else {
    double aest = fmod(utc + tz + 0.5/60.0, 24.0);
    if (verbose) {
      printf("%8.2f%8.2f%8.2f  %02d:%02d%8.2f\n", ra, dec, eot, (int)aest,
             (int)(60*fmod(aest,1.0)), elaz);
    } else {
      printf("  %02d:%02d%8.2f\n", (int)aest, (int)(60*fmod(aest,1.0)), elaz);
    }
  }

  return 0;
}

//----------------------------------------------------------------------------

int sundazel(
  char   mode,
  double azel,
  double longitude,
  double latitude,
  int    year,
  int    month,
  int    day,
  double *ra,
  double *dec,
  double *eot,
  double *utc,
  double *elaz)

{
  // Returns the UTC corresponding to the Sun's azimuth or elevation according
  // to mode:
  //   a) the Sun's azimuth specified in azel (deg),
  //   r) the Sun rising  above the elevation specified in azel (deg), or
  //   s) the Sun setting below the elevation specified in azel (deg).
  //
  // The observer's longitude and latitude are specified in degrees, and
  // year, month, and day refer to UTC (time zone 0h).
  //
  // Corresponding to the computed UTC, also returned are the Solar right
  // ascension (deg), declination (deg), the Equation of Time (min), and
  // solar elevation (deg, for mode == a), or azimuth (deg, otherwise).
  // Null pointers may be provided for quantities that are not required.
  //
  // Neither refraction nor the observer's elevation are accounted for.
  // Set elevation to -0°.833 for sunrise/set on the horizon for an observer
  // at sea level.
  //
  // Formulae from https://aa.usno.navy.mil/faq/docs/SunApprox.php
  //           and https://aa.usno.navy.mil/faq/docs/GAST.php
  // Validated against https://ssd.jpl.nasa.gov/horizons.cgi
  //               and https://www.esrl.noaa.gov/gmd/grad/solcalc

  const double PI  = 3.141592653589793238462643;
  const double D2R = PI / 180.0;
  const double R2D = 180.0 / PI;
  const double TOL = 0.0001;

  if (ra   == 0x0 &&
      dec  == 0x0 &&
      eot  == 0x0 &&
      utc  == 0x0 &&
      elaz == 0x0) {
    // Nothing to do!
    return 0;
  }

  // Compute the Julian Date at 0h UTC on the specified UTC date.
  // Adapted from SoFA routine iauCal2jd().
  int jm, jy;
  if (month < 1) {
    jy = year - 1 + month/12;
    jm = 12 + month%12;
  } else {
    jy = year + (month-1)/12;
    jm = (month-1)%12 + 1;
  }

  long km = (jm - 14)/12;
  double jd0 = (double)((1461L*(4800L + jy + km))/4L
                      + (367L*(jm - 2 - 12*km))/12L
                      - (3L*((4900L + jy + km)/100L))/4L
                      + day - 32075L) - 0.5;

  latitude *= D2R;
  double coslat = cos(latitude);
  double sinlat = sin(latitude);

  // Convert observer's longitude to hour.
  double lnghr = longitude / 15.0;

  // Set first approximation of UTC rise/set time to local noon (hr).
  double ut =  12.0 - lnghr;

  for (int i = 0; i < 2; i++) {
    // Julian Date at rise/set time.
    double jd = jd0 + ut/24.0;

    // Number of days since epoch J2000.0.
    double D = jd - 2451545.0;

    // Mean longitude of the Sun, corrected for aberration (deg).
    double L = fmod(280.459 + 0.98564736*D, 360.0);
    if (L < 0.0) L += 360.0;

    // Mean anomaly of the Sun (deg).
    double g = fmod(357.529 + 0.98560028*D, 360.0);

    // Ecliptic longitude and latitude of the Sun (deg), accurate to 1 arcmin.
    g *= D2R;
    double lambda = fmod(L + 1.915*sin(g) + 0.020*sin(2.0*g), 360.0);
    if (lambda < 0.0) lambda += 360.0;

    // Obliquity of the ecliptic (deg).
    double epsilon = 23.439 - 0.00000036*D;

    // Solar right ascension and declination (rad).
    lambda  *= D2R;
    epsilon *= D2R;
    double alpha = atan2(cos(epsilon)*sin(lambda), cos(lambda));
    double delta = asin(sin(epsilon)*sin(lambda));

    double cosdec = cos(delta);
    double sindec = sin(delta);

    // Convert to degrees and normalise the RA.
    alpha *= R2D;
    delta *= R2D;
    if (alpha < 0.0) alpha += 360.0;

    // Compute the hour angle at the specified azimuth or elevation (deg).
    double ha, cosha, sinha;
    if (mode == 'a') {
      // Sun at the specified azimuth.
      double tanaz = tan(azel*D2R);
      if (tanaz == 0.0) {
        ha = 0.0;
        cosha = 1.0;
        sinha = 0.0;

      } else {
        double cotaz = 1.0 / tanaz;
        double tandec = sindec / cosdec;
        double z = tandec*coslat;
        double r = sqrt(sinlat*sinlat + cotaz*cotaz);
        if (r < fabs(z)) {
          // The Sun does not pass through the specified azimuth.
          return 1;
        }

        // Normalise the azimuth.
        azel = fmod(azel, 360.0);
        if (azel < 0.0) azel += 360.0;

        double u = atan2(-cotaz, sinlat);
        double v = acos(z/r);

        // Select the appropriate root.
        for (int j = -1; j <= 1; j += 2) {
          ha = u + j*v;
          cosha = cos(ha);
          sinha = sin(ha);
          double az = 90.0 - atan2(tandec*coslat - cosha*sinlat, -sinha)*R2D;
          az = fmod(az, 360.0);
          if (az < 0.0) az += 360.0;
          if (fabs(az-azel) < TOL) break;
        }

        // Normalise the hour angle.
        ha *= R2D;
        if (ha < -180.0) {
          ha += 360.0;
        } else if (180.0 < ha) {
          ha -= 360.0;
        }
      }

    } else {
      // Sun at the specified elevation, rising or setting.
      double sinel = sin(azel*D2R);
      cosha = (sinel - sindec*sinlat) / (cosdec*coslat);

      if (cosha < -1.0) {
        // The Sun does not set.
        return 1;
      } else if (1.0 < cosha) {
        // The Sun does not rise.
        return 2;
      }

      if (mode == 'r') {
        // Sun rising above the specified elevation.
        ha = -acos(cosha);
      } else {
        // Sun setting below the specified elevation.
        ha =  acos(cosha);
      }

      sinha = sin(ha);
      ha *= R2D;
    }

    // Local sidereal time of sunrise/set.
    double lmst0 = (alpha + ha) / 15.0;

    // Greenwich mean sidereal time corresponding to UTC (hr).
    double gmst = fmod(18.697374558 + 24.06570982441908*D, 24.0);

    // Local mean sidereal time corresponding to UTC (hr).
    double lmst = fmod(gmst + lnghr, 24.0);

    // UTC of sunrise/set.
    ut = fmod(ut + (lmst0 - lmst)*1.00273790935, 24.0);

    // Copy or compute values to be returned.
    if (i) {
      // Solar right ascension (deg).
      if (ra) {
        *ra = alpha;
      }

      // Solar declination (deg).
      if (dec) {
        *dec = delta;
      }

      // Equation of time (min).
      if (eot) {
        *eot = (L - alpha) * 4.0;
        if (*eot < -720.0) {
          *eot += 1440.0;
        } else if (720.0 < *eot) {
          *eot -= 1440.0;
        }
      }

      // UTC of specified azimuth or elevation (hr).
      if (utc) {
        *utc = ut;
      }

      // Elevation (or azimuth) at the specified azimuth (or elevation) (deg).
      if (elaz) {
        if (mode == 'a') {
          // Compute the elevation.
          *elaz = asin(cosha*cosdec*coslat + sindec*sinlat)*R2D;

        } else {
          // Compute the azimuth.
          double tandec = sindec / cosdec;
          *elaz = 90.0 - atan2(tandec*coslat - cosha*sinlat, -sinha)*R2D;

          // Normalise.
          *elaz = fmod(*elaz, 360.0);
          if (*elaz < 0.0) *elaz += 360.0;
        }
      }
    }
  }

  return 0;
}
