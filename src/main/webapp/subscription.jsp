<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.math.BigDecimal, java.math.RoundingMode" %>
<%
    // =========================================================================
    // CÁLCULO AUTOMÁTICO DEL PRECIO DE LA SUSCRIPCIÓN (JAVA / BigDecimal)
    // Precio base mensual y descuentos progresivos según la duración elegida:
    //   1 mes: 0%  |  3 meses: 10%  |  6 meses: 15%  |  12 meses: 20%
    // Operaciones:
    //   subtotal  = precio base x meses            (multiplicación)
    //   descuento = subtotal x porcentaje / 100    (multiplicación y división)
    //   total     = subtotal - descuento           (resta)
    //   ahorro    = subtotal - total               (resta)
    //   por mes   = total / meses                  (división)
    // El resultado se entrega al navegador como JSON (window.StageLinkPricing).
    // =========================================================================
    final BigDecimal PRECIO_BASE = new BigDecimal("5.00");
    final int[] MESES = {1, 3, 6, 12};
    final int[] DESCUENTOS = {0, 10, 15, 20};

    StringBuilder preciosJson = new StringBuilder();
    preciosJson.append("{\"source\":\"server\",\"basePrice\":")
               .append(PRECIO_BASE.toPlainString()).append(",\"plans\":[");

    for (int i = 0; i < MESES.length; i++) {
        BigDecimal meses = new BigDecimal(MESES[i]);
        BigDecimal porcentaje = new BigDecimal(DESCUENTOS[i]);

        BigDecimal subtotal = PRECIO_BASE.multiply(meses);
        BigDecimal descuento = subtotal.multiply(porcentaje)
                .divide(new BigDecimal("100"), 2, RoundingMode.HALF_UP);
        BigDecimal total = subtotal.subtract(descuento);
        BigDecimal ahorro = subtotal.subtract(total);
        BigDecimal porMes = total.divide(meses, 2, RoundingMode.HALF_UP);

        String nombre = (MESES[i] == 1) ? "Plan de 1 mes" : "Plan de " + MESES[i] + " meses";

        if (i > 0) preciosJson.append(",");
        preciosJson.append("{\"id\":\"m").append(MESES[i]).append("\"")
                   .append(",\"name\":\"").append(nombre).append("\"")
                   .append(",\"months\":").append(MESES[i])
                   .append(",\"discountPercent\":").append(DESCUENTOS[i])
                   .append(",\"subtotal\":").append(subtotal.toPlainString())
                   .append(",\"discountAmount\":").append(descuento.toPlainString())
                   .append(",\"total\":").append(total.toPlainString())
                   .append(",\"savings\":").append(ahorro.toPlainString())
                   .append(",\"perMonth\":").append(porMes.toPlainString())
                   .append("}");
    }
    preciosJson.append("]}");
%>
<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="description"
	content="Activa tu suscripción de productora para publicar convocatorias en StageLink Auditions.">
<title>Suscripción · StageLink</title>

<!-- Icono vectorial SVG de la plataforma -->
<link rel="icon" type="image/svg+xml"
	href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 64 64'%3E%3Crect width='64' height='64' rx='16' fill='%230a0a0a'/%3E%3Cpath d='M18 18h30v8H27v7h17v8H27v10h-9z' fill='white'/%3E%3C/svg%3E">

<!-- Hoja de estilos general + estilos exclusivos de Productora (en ese orden) -->
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/styles.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/producer.css">

<!-- Precios calculados en el servidor (Java). Debe ir ANTES de los scripts de abajo -->
<script>window.StageLinkPricing = <%= preciosJson.toString() %>;</script>

<!-- Scripts: shell compartido, datos simulados y lógica del flujo (se ejecutan en orden) -->
<script src="${pageContext.request.contextPath}/javascript/app.js" defer></script>
<script src="${pageContext.request.contextPath}/javascript/producer-data.js" defer></script>
<script src="${pageContext.request.contextPath}/javascript/subscription.js" defer></script>
</head>
<body data-page="subscription">
	<!-- Enlace de accesibilidad para saltar directamente al contenido -->
	<a class="skip-link" href="#main-content">Saltar al contenido</a>

	<div class="app-frame">
		<!-- Barra lateral de navegación (la inyecta app.js) -->
		<aside class="sidebar" id="sidebar"></aside>

		<div class="main-column">
			<!-- Barra superior (la inyecta app.js) -->
			<header class="topbar" id="topbar"></header>

			<main class="content" id="main-content">
				<div class="page-heading">
					<div>
						<h1>Suscripción de productora</h1>
						<p>Activa un plan para publicar convocatorias y gestionar
							postulaciones. Elige tu plan, ingresa los datos de pago y confirma.</p>
					</div>
				</div>

				<!-- ============================================================= -->
				<!-- Panel: cuenta de Artista (no puede suscribirse)                -->
				<!-- ============================================================= -->
				<section class="role-guard card" id="subscription-role-guard" hidden>
					<div class="role-guard-inner">
						<span class="empty-icon"> <svg viewBox="0 0 24 24"
								fill="none" stroke="currentColor" stroke-width="1.8"
								aria-hidden="true">
                <path
									d="M4 21V4h11v17M15 9h5v12M8 8h3M8 12h3M8 16h3M2 21h20"></path>
              </svg>
						</span>
						<h2>Función exclusiva para productoras</h2>
						<p>La suscripción solo está disponible para cuentas de
							productora o compañía. Tu cuenta está registrada como artista.</p>
						<a class="button secondary" href="feed.jsp">Volver a
							audiciones</a>
					</div>
				</section>

				<!-- ============================================================= -->
				<!-- Panel: la productora ya tiene una suscripción activa           -->
				<!-- ============================================================= -->
				<section class="card" id="subscription-active" hidden>
					<div class="sub-guard">
						<div class="sub-guard-inner">
							<span class="success-icon" aria-hidden="true"> <svg
									viewBox="0 0 24 24" fill="none" stroke="currentColor"
									stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                  <path d="m5 12 5 5 9-10"></path>
                </svg>
							</span>
							<h2 style="margin-top: 18px">Ya tienes una suscripción activa</h2>
							<p id="active-summary">Puedes publicar convocatorias sin
								restricciones.</p>
							<div class="sub-guard-actions">
								<a class="button" href="create-audition.jsp">Crear
									convocatoria</a> <a class="button secondary" href="profile.jsp">Ver
									mi suscripción</a>
								<button class="button danger" type="button"
									id="cancel-subscription">Cancelar suscripción</button>
							</div>
						</div>
					</div>
				</section>

				<!-- ============================================================= -->
				<!-- Flujo de suscripción de 3 pasos                                -->
				<!-- ============================================================= -->
				<section id="subscription-flow" hidden>
					<ol class="stepper stepper-3" aria-label="Progreso de la suscripción">
						<li class="step is-active"><span class="step-number">1</span><span
							class="step-label">Plan</span></li>
						<li class="step"><span class="step-number">2</span><span
							class="step-label">Pago</span></li>
						<li class="step"><span class="step-number">3</span><span
							class="step-label">Confirmación</span></li>
					</ol>

					<!-- PASO 1: Elegir plan (las tarjetas las genera subscription.js) -->
					<section class="form-step" data-step="0" aria-labelledby="step-plan-title">
						<div class="card">
							<header class="surface-header">
								<h2 id="step-plan-title">Elige tu plan</h2>
							</header>
							<div class="surface-body">
								<p class="form-note" style="margin-bottom: 8px">Necesitas
									una suscripción activa para publicar convocatorias. Elige la
									duración: mientras más meses, mayor descuento. Los precios son
									ficticios y solo sirven para la demostración.</p>
								<p class="form-note" id="pricing-source" style="margin-bottom: 18px"></p>
								<div class="plan-grid" id="plan-grid" aria-live="polite"></div>
								<div class="form-actions">
									<a class="button secondary" href="create-audition.jsp">Cancelar</a>
								</div>
							</div>
						</div>
					</section>

					<!-- PASO 2: Datos de pago (formulario ficticio, sin envío al servidor) -->
					<section class="form-step" data-step="1" aria-labelledby="step-pay-title" hidden>
						<div class="pay-layout">
							<div class="card">
								<header class="surface-header">
									<h2 id="step-pay-title">Datos de pago</h2>
								</header>
								<div class="surface-body">
									<!-- Vista previa de la tarjeta en vivo -->
									<div class="card-preview" aria-hidden="true">
										<div class="card-preview-top">
											<span>StageLink</span> <span class="card-preview-chip"></span>
										</div>
										<div class="card-preview-number" id="preview-number">•••• •••• •••• ••••</div>
										<div class="card-preview-bottom">
											<div>
												<small>Titular</small> <strong id="preview-name">NOMBRE APELLIDO</strong>
											</div>
											<div>
												<small>Vence</small> <strong id="preview-expiry">MM/AA</strong>
											</div>
										</div>
									</div>

									<!--
                    IMPORTANTE: sin atributo "action" y sin "name" en los campos de tarjeta.
                    Los datos nunca se envían al servidor; subscription.js intercepta el
                    envío y solo conserva los últimos 4 dígitos para mostrarlos.
                  -->
									<form id="payment-form" novalidate autocomplete="on">
										<div class="auth-message" id="pay-error" role="alert"
											data-type="error" hidden style="margin-bottom: 16px"></div>

										<div class="form-grid">
											<label class="field span-2"><span class="field-label">Nombre
													del titular</span><input class="input" id="card-name" type="text"
												autocomplete="cc-name" maxlength="60"
												placeholder="Escribe cualquier nombre"></label> <label
												class="field span-2"><span class="field-label">Número
													de tarjeta</span><input class="input" id="card-number" type="text"
												inputmode="numeric" autocomplete="cc-number" maxlength="19"
												placeholder="4242 4242 4242 4242"><span
												class="field-hint">Para la demo puedes escribir
													cualquier número.</span></label> <label
												class="field"><span class="field-label">Vencimiento</span><input
												class="input" id="card-expiry" type="text" inputmode="numeric"
												autocomplete="cc-exp" maxlength="5" placeholder="MM/AA"></label>
											<label class="field"><span class="field-label">CVC</span><input
												class="input" id="card-cvc" type="password"
												inputmode="numeric" autocomplete="cc-csc" maxlength="4"
												placeholder="123"></label> <label
												class="field span-2"><span class="field-label">Correo
													para el recibo</span><input class="input" id="card-email"
												type="text" autocomplete="email"
												placeholder="Escribe cualquier correo"></label>
										</div>

										<p class="sim-note">
											<svg viewBox="0 0 24 24" fill="none" stroke="currentColor"
												stroke-width="1.8" stroke-linecap="round"
												stroke-linejoin="round" aria-hidden="true">
                        <circle cx="12" cy="12" r="9"></circle>
                        <path d="M12 11v6M12 7h.01"></path>
                      </svg>
											<span>Simulación de demostración: no se realiza ningún
												cobro ni se guardan los datos de tu tarjeta.</span>
										</p>

										<div class="form-actions">
											<button class="button secondary" type="button" data-prev-step>Anterior</button>
											<button class="button" type="submit" id="pay-submit">Pagar
												y suscribirme</button>
										</div>
									</form>
								</div>
							</div>

							<!-- Resumen del pedido -->
							<aside class="card pay-summary" aria-labelledby="summary-title">
								<h3 id="summary-title">Resumen del pedido</h3>
								<div class="pay-summary-row">
									<span>Plan</span> <strong id="summary-plan">—</strong>
								</div>
								<div class="pay-summary-row">
									<span>Duración</span> <strong id="summary-period">—</strong>
								</div>
								<div class="pay-summary-row">
									<span>Precio base por mes</span> <strong id="summary-price">—</strong>
								</div>
								<div class="pay-summary-row">
									<span>Subtotal</span> <strong id="summary-subtotal">—</strong>
								</div>
								<div class="pay-summary-row">
									<span id="summary-discount-label">Descuento</span> <strong id="summary-discount">—</strong>
								</div>
								<div class="pay-summary-row">
									<span>Ahorro total</span> <strong id="summary-savings" style="color: var(--success)">—</strong>
								</div>
								<div class="pay-summary-row is-total">
									<span>Total a pagar</span> <strong id="summary-total">—</strong>
								</div>
							</aside>
						</div>
					</section>

					<!-- PASO 3: Confirmación (procesando -> éxito) -->
					<section class="form-step" data-step="2" aria-labelledby="step-confirm-title" hidden>
						<div class="card">
							<div class="surface-body">
								<div class="pay-status" aria-live="polite">
									<!-- Estado: procesando -->
									<div class="pay-status-inner" id="pay-processing">
										<div class="spinner" role="status" aria-label="Procesando pago"></div>
										<h2 id="step-confirm-title">Procesando tu pago…</h2>
										<p>Estamos confirmando tu suscripción. No cierres esta
											página.</p>
									</div>

									<!-- Estado: éxito -->
									<div class="pay-status-inner" id="pay-success" hidden>
										<span class="success-icon" aria-hidden="true"> <svg
												viewBox="0 0 24 24" fill="none" stroke="currentColor"
												stroke-width="2" stroke-linecap="round"
												stroke-linejoin="round">
                        <path d="m5 12 5 5 9-10"></path>
                      </svg>
										</span>
										<h2>¡Suscripción activada!</h2>
										<p>Ya puedes publicar convocatorias y gestionar tus
											postulaciones.</p>
										<div class="receipt">
											<div>
												<span>Plan</span> <strong id="receipt-plan">—</strong>
											</div>
											<div>
												<span>Importe</span> <strong id="receipt-amount">—</strong>
											</div>
											<div>
												<span>Tarjeta</span> <strong id="receipt-card">—</strong>
											</div>
											<div>
												<span>Referencia</span> <strong id="receipt-ref">—</strong>
											</div>
											<div>
												<span>Próxima renovación</span> <strong id="receipt-renews">—</strong>
											</div>
										</div>
										<div class="sub-guard-actions">
											<a class="button" href="create-audition.jsp">Crear mi
												primera convocatoria</a> <a class="button secondary"
												href="dashboard.jsp">Ir a Gestión</a>
										</div>
									</div>
								</div>
							</div>
						</div>
					</section>
				</section>
			</main>

			<!-- Barra de navegación inferior móvil (la inyecta app.js) -->
			<nav class="mobile-nav" id="mobile-nav"></nav>
		</div>
	</div>
</body>
</html>
