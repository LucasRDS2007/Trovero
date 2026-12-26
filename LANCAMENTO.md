# Lançamento do Trovero

Lista do que falta até a Google Play, em ordem. **[V]** é com o dono, **[E]** é com a IA.

## 1. Teste com o professor
- [ ] **[V]** Instalar o `Trovero-teste.apk` no S24 e testar: login do Google, foto e link compartilhado.
- [ ] **[V]** Google Cloud > Público-alvo > Usuários de teste: incluir o e-mail de cada pessoa que vai usar o login do Google.
- [ ] **[V]** Mandar o arquivo e pedir que anotem onde travaram.

## 2. Conta da Google Play
- [ ] **[V]** Escolher o e-mail da conta, com verificação em duas etapas.
- [ ] **[V]** Antes de pagar, conferir quais dados pessoais ficam públicos na loja.
- [ ] **[V]** Pagar a taxa única de US$ 25, com cartão no próprio nome.
- [ ] **[V]** Enviar o documento e confirmar o celular pelo app Play Console.
- [ ] **[V]** Criar o perfil de pagamentos, para receber pelo Pro.

## 3. Política de privacidade e site
- [ ] **[E]** Escrever a página inicial, a política de privacidade e a página de exclusão de conta.
- [ ] **[V]** Ler e aprovar os textos.
- [ ] **[E]** Preparar as páginas para um endereço gratuito. **[V]** Publicar.
- [ ] **[V]** Google Cloud > Branding: preencher com os endereços das páginas.
- [ ] **[V]** Google Cloud > Público-alvo: publicar o app, para qualquer pessoa entrar com o Google.

## 4. Firebase
- [x] **[V]** Adicionar o Firebase ao projeto do Google Cloud que já existe, sem criar outro, com o Google Analytics ligado.
- [x] **[V]** Registrar o app Android `com.trovero.app` e baixar o `google-services.json`.
- [x] **[E]** Remote Config (feature flags): ligar e desligar funções sem lançar versão nova, com um valor padrão no app para quando não houver internet.
- [x] **[E]** Analytics: registrar só o uso das funções. Nunca nomes de itens, categorias, comentários, observações ou links.
- [x] **[E]** Pedir permissão antes de registrar qualquer coisa, com opção no Perfil para mudar.
- [x] **[E]** Crashlytics: avisa quando o app fecha sozinho e em qual parte.
- [ ] **[E]** Incluir tudo isso na política de privacidade.

## 5. Trovero Pro
- [ ] **[V]** Definir o limite de fotos. Sugestão: 100 no grátis e 1.000 no Pro.
- [ ] **[V]** Definir o preço. Sugestão: R$ 4,90 por mês ou R$ 39,90 por ano.
- [ ] **[V]** Definir o que acontece com quem cancela. Sugestão: nada é apagado; só não entram fotos novas acima do limite.
- [ ] **[E]** Criar a compra, o limite de fotos (conferido também no banco) e os extras: cores, ícones e cartões.

## 6. Versão da loja
- [ ] **[E]** Criar a assinatura definitiva do app. **[V]** Guardar a chave e a senha no gerenciador de senhas.
- [ ] **[V]** Cadastrar a assinatura da loja no Google Cloud, para o login do Google funcionar.
- [ ] **[V]** Pedir a alguém fluente para revisar o inglês e o espanhol.

## 7. Página na loja
- [ ] **[E]** Textos nos três idiomas, ícone, imagem de capa e capturas de tela. **[V]** Aprovar.
- [ ] **[V]** Preencher os formulários de dados coletados, faixa etária e anúncios. **[E]** Passar as respostas.
- [ ] **[V]** Cadastrar os preços do Pro.

## 8. Teste fechado
- [ ] **[V]** Juntar de 15 a 20 pessoas com Android. O Google exige 12 inscritas por 14 dias seguidos.
- [ ] **[V]** Pedir que usem de verdade durante o período.
- [ ] **[E]** Corrigir o que aparecer.
- [ ] **[V]** Pedir a liberação para publicar.

## 9. Lançamento
- [ ] **[V]** Reservar o mesmo @ no Instagram e no TikTok e postar desde umas quatro semanas antes.
- [ ] **[V]** Publicar e postar o vídeo principal com o link.
- [ ] **[V]** Olhar o Supabase toda semana: espaço das fotos e risco de pausa por pouco uso.
