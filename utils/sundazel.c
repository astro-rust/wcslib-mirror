// $Id: sundazel.c,v 0.3 2019/10/06 07:35:51 mcalabre Exp $

#include <math.h>
#include <time.h>
#include <stdio.h>
#include <stdlib.h>


int sundazel(char mode, double azel, double longitude, double latitude,
  int year, int month, int day,
  double *ra, double *dec, double *eot, double *utc, double *elaz);

int refract(double el, double *corr);

const double lng = +151.18130;
const double lat =  -33.85865;
const double tz  =  +10.0;

char usage[] =
"Usage: sundazel [option] [yyyymmdd]\n"
"\n"
"sundazel computes the time (AEST, without DST correction) of the Sun's\n"
"passage through the specified azimuth or apparent elevation (i.e. corrected\n"
"for refraction), rising or setting, for 7 Sorrie St, Balmain on the\n"
"specified date (default today).\n"
"Also printed is the complementary apparent elevation or azimuth, in deg.\n"
"\n"
"Options:\n"
"  -a <az>      Solar azimuth (deg).\n"
"  -r <el>      Apparent Solar elevation, rising  (deg).\n"
"  -s <el>      Apparent Solar elevation, setting (deg).\n"
"  -R           Sunrise.\n"
"  -S           Sunset.\n"
"  -v           Also print the Sun's elevation (or azimuth), right ascension\n"
"               and declination (deg), and the Equation of Time (min).\n"
"\n"
"Sunrise and sunset correspond to first/last contact of the Sun's limb on\n"
"the horizon, corresponding to apparent elevation -0.267 deg.  If no\n"
"options are specified, the default is to calculate the time of sunset\n"
"If more than one option is specified, only the last is effective.\n";


int main(int argc, char **argv)

{
  char   mode = 'S';
  int    date = 0, i, iy, im, id, verbose = 0;
  double azel = 0.0;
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

    case 'R':
    case 'S':
      // No arguments.
      mode = argv[i][1];
      break;

    case 'v':
      verbose = 1;
      break;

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
    printf("  %02d:%02d%8.2f", (int)aest, (int)(60*fmod(aest,1.0)), elaz);
    if (verbose) {
      printf("%8.2f%8.2f%8.2f", ra, dec, eot);
    }
    printf("\n");
  }

  return 0;
}

//============================================================================
// sundazel() - Compute UTC for the given Solar azimuth or elevation
// -----------------------------------------------------------------
// sundazel() computes the UTC for the given Solar azimuth or apparent
// elevation.
//
// Corresponding to the computed UTC, also returned are the Solar right
// ascension, declination, the Equation of Time, and either the Solar
// elevation or azimuth.
//
// Given:
//   mode      char      A single-character code indicating what UTC is
//                       to be computed for:
//                         a: the Sun's azimuth specified in azel (deg),
//                         r: the Sun rising  above the apparent elevation
//                            specified in azel (deg), or
//                         s: the Sun setting below the apparent elevation
//                            specified in azel (deg),
//                         R: sunrise,
//                         S: sunset.
//   azel      double    For mode == 'a', the Solar azimuth required; for
//                       mode == 'r' or mode == 's', the apparent elevation
//                       [deg].
//   longitude double    The observer's longitude [deg].
//   latitude  double    The observer's latitude [deg].
//   year      int       Year.
//   month     int       Month.
//   day       int       Day of month.
//
// Returned:
//   ra        double*   Solar right ascension [deg].
//   dec       double*   Solar declination [deg]
//   eot       double*   Equation of Time [min].
//   utc       double*   UTC [hr].
//   elaz      double*   For mode == 'a', the apparent Solar elevation at the
//                       given azimuth, else the Solar azimuth at the given
//                       apparent elevation, or at sunrise/set [deg].
//
// Function return value:
//             int       Status return value:
//                         0: Success.
//                         1: The Sun does not attain the requested azimuth or
//                            apparent elevation on the date specified.
//
// Notes:
//   1: Null pointers may be provided for any of the returned values that are
//      not required.
//
//   2: Atmospheric refraction is accounted for using a simple model.
//      Specify apparent elevation = 0 for the centre of the Sun observed to
//      be on the horizon.
//
//   3: Sunrise/set is taken as the time of first/last contact of the Sun's
//      limb with the horizon, whereas its apparent elevation refers to the
//      centre of its disk.  Thus its 16 arcmin mean radius must be taken into
//      account.  Set apparent elevation to -0°.2667 for sunrise/set on the
//      horizon for an observer at sea level.
//
//   4. An adjustment to the rise/set elevation may be needed to account for
//      the observer's altitude.
//
//   5: Twilight is defined to start and end when the Sun's elevation is
//         -6 deg: Civil twilight,
//        -12 deg: Nautical twilight,
//        -18 deg: Astronomical twilight.
//
//   6: Formulae from aa.usno.navy.mil/faq/docs/SunApprox.php
//                    aa.usno.navy.mil/faq/docs/GAST.php
//
//   7: Validated against ssd.jpl.nasa.gov/horizons.cgi
//                    and www.esrl.noaa.gov/gmd/grad/solcalc
//
//============================================================================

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

  // Number of days since epoch J2000.0.
  double D0 = jd0 - 2451545.0;

  latitude *= D2R;
  double coslat = cos(latitude);
  double sinlat = sin(latitude);

  // Convert observer's longitude to hour.
  double lnghr = longitude / 15.0;

  // Set first approximation of UTC rise/set time to local noon (hr).
  double ut =  12.0 - lnghr;

  for (int i = 0; i < 2; i++) {
    double D = D0 + ut/24.0;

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

    // Sun-Earth distance (AU).
    double R = 1.00014 - 0.01671*cos(g) - 0.00014*cos(2.0*g);

    // Solar radius (deg).
    double SD = 0.2666 / R;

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
      // Sun at the specified apparent elevation, rising or setting.
      double el;
      if (mode == 'R' || mode == 'S') {
        // Sunrise/set.
        el = -SD;
      } else {
        el = azel;
      }

      // Correct for refraction.
      double corr;
      refract(el, &corr);
      el -= corr;

      double sinel = sin(el*D2R);
      cosha = (sinel - sindec*sinlat) / (cosdec*coslat);

      if (cosha < -1.0) {
        // The Sun does not set.
        return 1;
      } else if (1.0 < cosha) {
        // The Sun does not rise.
        return 2;
      }

      if (mode == 'r' || mode == 'R') {
        // Sun rising above the specified elevation.
        ha = -acos(cosha);
      } else {
        // Sun setting below the specified elevation.
        ha =  acos(cosha);
      }

      sinha = sin(ha);
      ha *= R2D;
    }

    // Local apparent sidereal time of sunrise/set.
    double last0 = (alpha + ha) / 15.0;

    // Greenwich mean sidereal time corresponding to UTC (hr).
    double gmst = fmod(6.697374558 + 0.06570982441908*D0 + 1.00273790935*ut,
                       24.0);

    // Longitude of the ascending node of the Moon (deg).
    double omega = 125.04 - 0.052954*D;

    // Approximate nutation in longitude (hr).
    double dpsi = -0.000319*sin(omega*D2R) - 0.000024*sin(2.0*L*D2R);

    // Equation of the Equinoxes (hr).
    double eqeq = dpsi*cos(epsilon);

    // Greenwich apparent sidereal time corresponding to UTC (hr).
    double gast = gmst + eqeq;

    // Local apparent sidereal time corresponding to UTC (hr).
    double last = fmod(gast + lnghr, 24.0);

    // UTC of sunrise/set.
    ut = fmod(ut + (last0 - last)*1.00273790935, 24.0);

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
          // Compute the true elevation.
          *elaz = asin(cosha*cosdec*coslat + sindec*sinlat)*R2D;

          // Correct for refraction.
	  double corr;
	  refract(*elaz, &corr);
	  *elaz += corr;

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


//============================================================================
// refract() - Compute a correction for atmospheric refraction
// -----------------------------------------------------------
// sundazel() computes an approximate correction for atmospheric refraction.
//
// Given:
//   el        double    True (geometric) Solar elevation [deg].
//
// Returned:
//   corr      double*   Correction to be added to the true Solar elevation to
//                       give the apparent elevation [deg].
//
// Function return value:
//             int       Status return value:
//                         0: Success.
//
// Notes:
//   1: Formulae from www.esrl.noaa.gov/gmd/grad/solcalc/calcdetails.html
//
//============================================================================

int refract(
  double el,
  double *corr)

{
  const double PI  = 3.141592653589793238462643;
  const double D2R = PI / 180.0;

  // Compute the correction in arcsec.
  if (el < -0.575) {
    *corr = -20.744 / tan(el*D2R);

  } else if (el < 5.0) {
    *corr = 1735.0 - (518.2 - (103.4 - (12.79 - 0.711*el)*el)*el)*el;

  } else if (el < 85.0) {
    double cotel = 1.0 / tan(el*D2R);
    double cot2el = cotel*cotel;
    *corr = (58.1 - (0.07 - 0.000086*cot2el)*cot2el)*cotel;

  } else {
    *corr = 0.0;
  }

  // Arcsec to degrees.
  *corr /= 3600.0;

  return 0;
}
